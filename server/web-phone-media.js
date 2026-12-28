// Both layouts share the same editor, per-session drafts and send receipts.
// A single non-editable chip occupies one cursor position, regardless of its label.
function createMedia(){
  const add=el("attach"),pick=el("phone-files"),mic=el("voice"),box=el("mixed-editor");
  const meter=el("recorder"),clock=el("voice-clock"),levels=el("voice-levels");
  const pause=el("pause-voice"),stop=el("finish-voice"),cancel=el("discard-voice");
  const limit=8*1024*1024,block=393216,rate=16000,maxSamples=5*3600*rate;
  const local=new Map();
  const secureMessage="麦克风需要 HTTPS。切换入口前请先保留草稿。";
  let serial=0,anchor=[0,0],choosing=null,rec=null,player=null,progress="",retrieving=null;
  function notify(message){issue=message;controls()}
  function title(button,name){
    button.setAttribute("aria-label",name);
    button.dataset.tip=name;
  }
  if(handset)title(add,"添加附件");
  else{
    add.after(meter);
    box.setAttribute("aria-keyshortcuts","Enter");
    for(const b of [pause,stop,cancel])b.dataset.tip=b.getAttribute("aria-label");
  }
  for(let i=0;i<24;i++)levels.append(document.createElement("i"));

  function append(parts,item){
    if(typeof item==="string"){
      if(!item)return;
      const prev=parts.at(-1);
      if(prev?.kind==="text")prev.text+=item;
      else parts.push({kind:"text",text:item});
    }else if(item)parts.push(item);
  }
  const width=p=>p.kind==="text"?p.text.length:1;
  const length=parts=>parts.reduce((n,p)=>n+width(p),0);
  const value=parts=>parts.map(p=>p.kind==="text"?p.text:"").join("");
  function read(root=box){
    if(root===box&&box.hidden)return input.value?[{kind:"text",text:input.value}]:[];
    const parts=[];
    function visit(n){
      if(n.nodeType===3){append(parts,n.data);return}
      if(n.dataset?.part){
        const part=local.get(n.dataset.part);
        if(part)append(parts,part);
        return;
      }
      if(n.nodeName==="BR"){if(!n.hasAttribute("data-tail")&&(n.nextSibling||n.previousSibling))append(parts,"\n");return}
      if((n.nodeName==="DIV"||n.nodeName==="P")&&n!==root&&n.previousSibling)append(parts,"\n");
      for(const child of n.childNodes)visit(child);
    }
    visit(root);
    return parts;
  }
  function caret(){
    if(box.hidden)return [input.selectionStart,input.selectionEnd];
    const s=getSelection();
    if(!s?.rangeCount)return anchor;
    const r=s.getRangeAt(0);
    if(!box.contains(r.commonAncestorContainer))return anchor;
    const count=(node,n)=>{
      const prefix=document.createRange();
      prefix.selectNodeContents(box);prefix.setEnd(node,n);
      return length(read(prefix.cloneContents()));
    };
    const a=count(r.startContainer,r.startOffset);
    anchor=[a,r.collapsed?a:count(r.endContainer,r.endOffset)];
    return anchor;
  }
  function select(range,focus){
    anchor=range;
    const field=box.hidden?input:box;
    if(focus&&!field.matches(":focus"))field.focus({preventScroll:true});
    if(box.hidden){input.setSelectionRange(...range);return}
    if(!field.matches(":focus"))return;
    function point(offset){
      let index=0;
      for(const n of box.childNodes){
        const text=n.nodeType===3,span=text?n.length:1;
        if(text&&offset<=span)return [n,offset];
        if(!offset)return [box,index];
        offset-=span;index++;
      }
      return [box,index];
    }
    const r=document.createRange();
    r.setStart(...point(range[0]));r.setEnd(...point(range[1]));
    const s=getSelection();s.removeAllRanges();s.addRange(r);
    const rect=r.getBoundingClientRect(),bounds=box.getBoundingClientRect();
    if(rect.height&&rect.bottom>bounds.bottom)box.scrollTop+=rect.bottom-bounds.bottom+3;
    if(rect.height&&rect.top<bounds.top)box.scrollTop-=bounds.top-rect.top;
  }
  function snapshot(){
    if(box.hidden)return null;
    const [start,end]=caret();
    return {parts:read(),start,end,top:box.scrollTop};
  }
  function paint(parts,range,focus=false){
    local.clear();box.replaceChildren();
    const rich=parts.some(p=>p.kind!=="text");
    input.value=value(parts);
    input.hidden=rich;box.hidden=!rich;
    if(rich&&!input.disabled&&box.contentEditable!=="true")box.contentEditable="true";
    if(rich){
      for(const p of parts){
        if(p.kind!=="text")local.set(p.uid,p);
        sentParts(box,[p],bind,true);
      }
      // Without a real final line box, mobile engines insert before a
      // trailing newline even when the Range reports the correct offset.
      if(parts.at(-1)?.text?.endsWith("\n")){
        const tail=document.createElement("br");
        tail.dataset.tail="";box.append(tail);
      }
    }
    select(range,focus);
    if(!focus&&rich)box.scrollTop=box.scrollHeight;
    if(player?.local&&!local.has(player.key))silence();
  }
  function restore(draft){
    const start=draft?.start||0;
    paint(draft?.parts||[{kind:"text",text:draft?.value||""}],[start,draft?.end??start]);
    if(!box.hidden)box.scrollTop=draft?.top||0;
  }
  function edit(parts,range,focus){
    paint(parts,range,focus);
    rememberDraft(true);issue="";size();controls();
  }
  function splice(incoming,[a,b]=caret(),focus=false){
    const left=[],right=[];
    let i=0;
    for(const p of read()){
      const end=i+width(p);
      if(p.kind==="text"){
        append(left,p.text.slice(0,Math.max(0,a-i)));
        append(right,p.text.slice(Math.max(0,b-i)));
      }else if(end<=a)left.push(p);
      else if(i>=b)right.push(p);
      i=end;
    }
    const parts=[];
    for(const p of [...left,...incoming,...right])append(parts,p.kind==="text"?p.text:p);
    const files=parts.filter(p=>p.kind!=="text");
    if(files.length>16)return notify("每条消息最多添加 16 个附件，含语音。");
    if(files.reduce((n,p)=>n+(p.kind==="file"?p.size:0),0)>limit)return notify("普通附件合计不能超过 8 MiB。");
    if(value(parts).length>8000)return notify("文字最多 8000 个字符。");
    const at=length(left)+length(incoming);
    edit(parts,[at,at],focus);
  }
  function erase(uid){
    let i=0;
    for(const p of read()){
      if(p.uid===uid){splice([],[i,i+1],box.matches(":focus"));return}
      i+=width(p);
    }
  }
  document.addEventListener("selectionchange",()=>{if(!box.hidden&&box.matches(":focus"))caret()});
  box.addEventListener("focus",()=>{if(getSelection()?.rangeCount===0)select(anchor,false)});
  box.addEventListener("input",()=>{
    const parts=read(),range=caret();
    if(!parts.some(p=>p.kind!=="text")){edit(parts,range,true);return}
    input.value=value(parts);
    for(const [key,p] of local)if(!parts.includes(p)){
      local.delete(key);if(player?.key===key)silence();
    }
    rememberDraft(true);issue="";controls();
  });
  box.addEventListener("beforeinput",event=>{
    if(!event.cancelable||event.isComposing)return;
    const type=event.inputType;
    if(type==="insertParagraph"||type==="insertLineBreak"){
      event.preventDefault();splice([{kind:"text",text:"\n"}],caret(),true);
    }else if(type==="deleteContentBackward"||type==="deleteContentForward"){
      const [a,b]=caret(),at=type==="deleteContentBackward"?a-1:a;
      let i=0;
      for(const p of read()){
        if(p.kind!=="text"&&(a===b?i===at:i>=a&&i<b)){
          event.preventDefault();splice([],a===b?[at,at+1]:[a,b],true);return;
        }
        i+=width(p);
      }
    }else if(type==="insertFromDrop"||type.startsWith("format")||type.startsWith("history")){
      event.preventDefault();
    }
  });
  box.addEventListener("drop",e=>e.preventDefault());
  // Files win over the text/HTML previews supplied by the same paste.
  // A pasted path is plain text. Only read bytes provided by this event.
  function paste(e){
    const data=e.clipboardData;
    if(!data||e.defaultPrevented)return;
    if(input.disabled||rec){e.preventDefault();return}
    const files=Array.from(data.files||[]);
    if(!files.length){
      for(const item of data.items||[]){
        const file=item.kind==="file"&&item.getAsFile();
        if(file)files.push(file);
      }
    }
    if(files.length){
      e.preventDefault();
      insertFiles(files,caret());
      return;
    }
    if(box.hidden)return; // Keep native textarea selection, undo and plain-text paste.
    e.preventDefault();
    const text=data.getData("text/plain").replace(/\r\n?/g,"\n");
    if(text)splice([{kind:"text",text}],caret(),true);
  }
  for(const field of [input,box])field.addEventListener("paste",paste);
  function insertFiles(files,range){
    if(!files.length||input.disabled||rec)return;
    if(files.some(f=>!f.name||Array.from(f.name).length>255||/[\x00-\x1f/\\:]/.test(f.name)))
      return notify("文件名过长或含有不支持的符号，请改名后再选。");
    splice(files.map(blob=>({kind:"file",uid:String(++serial),name:blob.name,size:blob.size,blob})),range,!handset);
  }
  for(const button of [add,mic])button.addEventListener("pointerdown",()=>{if(!box.hidden)caret()});
  add.addEventListener("click",()=>{
    choosing={id,range:caret()};pick.value="";pick.click();
  });
  pick.addEventListener("change",()=>{
    if(choosing&&choosing.id===id)insertFiles([...pick.files],choosing.range);
    choosing=null;pick.value="";
  });

  // Keep PCM in short immutable chunks. Dropping the microphone on pause
  // leaves the sample clock and completed chunks untouched.
  function header(samples,hz){
    const bytes=new ArrayBuffer(44),v=new DataView(bytes);
    const tag=(at,name)=>Array.from(name,(x,i)=>v.setUint8(at+i,x.charCodeAt(0)));
    const u32=(i,x)=>v.setUint32(i,x,true),u16=(i,x)=>v.setUint16(i,x,true);
    tag(0,"RIFF");u32(4,samples*2+36);tag(8,"WAVEfmt ");u32(16,16);
    u16(20,1);u16(22,1);u32(24,hz);u32(28,hz*2);u16(32,2);u16(34,16);
    tag(36,"data");u32(40,samples*2);
    return bytes;
  }
  function flush(r){
    if(!r.used)return;
    r.pieces.push(new Blob([r.buffer.subarray(0,r.used)]));
    r.used=0;
  }
  async function longWave(pieces,n){
    // The provider accepts at most 500 MB. Only very long takes use 8 kHz.
    const out=[header(Math.floor(n/2),8000)];
    for(let i=0;i<pieces.length;i++){
      const source=new Int16Array(await pieces[i].arrayBuffer());
      const dest=new Int16Array(source.length>>1);
      for(let j=0;j<dest.length;j++)dest[j]=(source[j*2]+source[j*2+1])>>1;
      out.push(new Blob([dest]));pieces[i]=null;
    }
    return new Blob(out,{type:"audio/wav"});
  }
  function wave(r){
    flush(r);
    const size=r.samples*2+44,small=size<=500000000;
    const p={kind:"voice",uid:String(++serial),name:"voice.wav",size:small?size:44+2*Math.floor(r.samples/2),
      millis:Math.floor(r.samples*1000/rate)};
    if(small)p.blob=new Blob([header(r.samples,rate),...r.pieces],{type:"audio/wav"});
    else p.ready=longWave(r.pieces,r.samples).then(blob=>p.blob=blob,()=>null);
    return p;
  }
  function release(r){
    const segment=r.segment;
    r.segment=null;
    if(!segment)return;
    if(segment.processor){
      segment.processor.onaudioprocess=null;
      segment.processor.disconnect();
    }
    segment.source?.disconnect();
    segment.stream?.getTracks().forEach(t=>t.stop());
    segment.ctx?.close().catch(()=>{});
  }
  function tick(r){
    if(rec!==r)return;
    const loading=r.status==="opening",paused=r.status==="paused";
    const stalled=!paused&&!loading&&performance.now()-r.last>1600;
    const elapsed=duration(r.samples/rate,false);
    const prefix=paused?"已暂停":stalled?"等待音频":"正在录音";
    clock.textContent=handset?(loading?"正在连接":stalled?"等待音频":elapsed):
      loading?(r.samples?"正在继续录音…":"正在启动麦克风…"):prefix+" "+elapsed;
    meter.classList.toggle("paused",paused);
    pause.disabled=loading;
    stop.disabled=loading&&!r.samples;
    levels.hidden=loading||paused||stalled;
    if(!levels.hidden){
      const bars=levels.children;
      for(let i=0;i<bars.length-1;i++)bars[i].style.height=bars[i+1].style.height||"3px";
      bars[bars.length-1].style.height=3+Math.round(18*Math.min(1,Math.sqrt(r.volume)*2))+"px";
    }
  }
  function hold(r){
    release(r);r.status="paused";
    title(pause,"继续录音");
    pause.replaceChildren(actionIcon("play"));
    tick(r);
  }
  function finish(save=true,quiet=false){
    const r=rec;
    if(!r)return;
    rec=null;clearInterval(r.timer);release(r);
    meter.hidden=true;
    if(save&&r.samples>=rate/10){
      const p=wave(r);
      if(!handset&&!quiet)controls(); // Re-enable the editor before restoring the desktop caret.
      splice([p],r.range,!handset&&!quiet);
    }else if(save&&!quiet)issue="录音过短或没有收到声音，请重新录制。";
    controls();
  }
  function feed(r,pcm,hz){
    let energy=0;
    for(let i=0;i<pcm.length;i++){
      const sample=pcm[i];
      energy+=sample*sample;
      r.sum+=sample;r.count++;r.phase+=rate;
      if(r.phase<hz)continue;
      r.phase-=hz;
      const value=r.sum/r.count;
      r.buffer[r.used++]=Math.round(Math.max(-1,Math.min(1,value))*(value<0?32768:32767));
      r.sum=0;r.count=0;
      if(r.used===r.buffer.length)flush(r);
      if(++r.samples===maxSamples){finish();return}
    }
    r.last=performance.now();
    r.volume=Math.sqrt(energy/pcm.length);
  }
  async function begin(r){
    issue="";
    const seg={};
    r.segment=seg;r.status="opening";r.volume=0;r.phase=r.count=r.sum=0;
    pause.replaceChildren(actionIcon("pause"));title(pause,"暂停录音");
    meter.hidden=false;tick(r);controls();
    try{
      const Context=window.AudioContext||window.webkitAudioContext;
      seg.ctx=new Context();
      // Start both operations during the initiating touch on iOS.
      const resumed=seg.ctx.resume();
      resumed.catch(()=>{});
      const stream=await navigator.mediaDevices.getUserMedia({audio:{channelCount:1}});
      if(r.segment!==seg){stream.getTracks().forEach(t=>t.stop());return}
      seg.stream=stream;
      await resumed;
      if(r.segment!==seg)return;
      seg.source=seg.ctx.createMediaStreamSource(stream);
      seg.processor=seg.ctx.createScriptProcessor(4096,1,1);
      seg.processor.onaudioprocess=event=>{
        if(r.segment===seg)feed(r,event.inputBuffer.getChannelData(0),event.inputBuffer.sampleRate);
      };
      seg.source.connect(seg.processor);
      // The unmodified output buffer is silence, never a microphone monitor.
      seg.processor.connect(seg.ctx.destination);
      stream.getAudioTracks()[0].onended=()=>{
        if(r.segment===seg){hold(r);notify("麦克风已断开，可以继续录音或结束并插入。")}
      };
      r.status="active";r.last=performance.now();tick(r);
    }catch(error){
      if(r.segment!==seg)return;
      if(r.samples)hold(r);else finish(false);
      notify(error.name==="NotAllowedError"?"没有麦克风权限，请在浏览器设置中允许录音。":"麦克风无法启动，请检查设备和浏览器权限。");
    }
  }
  mic.addEventListener("click",()=>{
    if(rec||input.disabled)return;
    if(!window.isSecureContext)return notify(secureMessage);
    if(!navigator.mediaDevices?.getUserMedia||!(window.AudioContext||window.webkitAudioContext))
      return notify("当前浏览器不支持录音，可用「＋」选择音频文件。");
    if(local.size>=16)return notify("每条消息最多 16 个附件，含语音。");
    silence();
    const range=caret();
    if(document.activeElement===box||document.activeElement===input)document.activeElement.blur();
    for(const bar of levels.children)bar.style.height="3px";
    const r=rec={range,pieces:[],buffer:new Int16Array(65536),samples:0,used:0};
    r.timer=setInterval(()=>tick(r),95);
    begin(r);
  });
  cancel.addEventListener("click",()=>finish(false));
  pause.addEventListener("click",()=>{
    if(rec?.status==="active")hold(rec);else if(rec?.status==="paused")begin(rec);
  });
  stop.addEventListener("click",()=>finish());
  document.addEventListener("visibilitychange",()=>{
    if(document.hidden&&rec&&rec.status!=="paused")hold(rec);
    if(document.hidden)silence();
  });
  window.addEventListener("pagehide",()=>{if(rec)hold(rec);silence()});

  const problems={
    restricted:"此设备仅可查看会话。",reconnected:"连接已更新，请核对会话后重试。",
    missing:"找不到会话或附件。","invalid-attachment":"附件不完整或格式不正确，请重新发送。",
    "not-ready":"会话暂未就绪，请稍后重试。","upload-busy":"上传较多，请稍后再试。",
    "stale-context":"当前上下文已变化，无法重试这条语音。","queue-full":"任务队列已满，请稍后再试。"
  };
  async function request(key,binding,op,payload){
    const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),60000);
    try{
      const headers={"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1",
        "X-Rewire-Session":key,"Content-Type":"application/json"};
      if(op==="web-block")headers["X-Rewire-Upload"]="block-v1";
      const res=await sessionFetch({method:"POST",headers,cache:"no-store",
        body:JSON.stringify({...payload,binding,op}),signal:controller.signal});
      const data=await res.json();
      if(!res.ok||data.ok!==true)throw Error(problems[data.reason]||"附件处理失败，请稍后重试。");
      return data;
    }finally{clearTimeout(timer)}
  }
  // Only turn-scoped reply metadata can reach these controls. No URL from
  // Markdown is ever passed to the browser as an image source.
  const previews=new Map();
  let viewer=null,watch=null;
  function resetPreviews(clear=false){
    watch?.disconnect();watch=null;
    if(clear){previews.clear();viewer?.close()}
  }
  function imageSource(blob,mime){
    return new Promise((resolve,reject)=>{
      const reader=new FileReader();
      reader.onerror=()=>reject(Error());
      reader.onload=()=>resolve(reader.result);
      reader.readAsDataURL(blob.slice(0,blob.size,mime));
    });
  }
  async function enlarge(file,alt,thumbnail){
    if(!view||!canWrite||viewer)return;
    const panel=viewer=document.createElement("dialog"),bar=document.createElement("header");
    panel.className="picture-viewer";panel.autofocus=true;
    panel.setAttribute("aria-label","图片预览 · "+file.name);
    const info=label("div","","picture-info"),name=label("bdi",file.name);
    const details=label("span","","picture-details");
    const size=file.size<1024?file.size+" B":file.size<1048576?
      Math.ceil(file.size/1024)+" KB":Number((file.size/1048576).toFixed(2))+" MB";
    name.title=file.name;details.textContent=size;info.append(name,details);
    const zoom=label("button","","picture-zoom"),zoomText=label("span","");
    zoom.append(zoomText);
    function zoomLabel(actual){
      const caption=actual?"适应窗口":"原始大小";
      zoomText.textContent=caption;zoom.title=caption;
      zoom.setAttribute("aria-label",caption);
      zoom.dataset.short=actual?"适应":"1:1";
    }
    zoomLabel(false);
    const save=label("button","","picture-save"),close=label("button","","picture-close");
    save.append(actionIcon("download"),label("span","保存原图"));
    save.setAttribute("aria-label","保存原图");save.title="保存原图";
    close.append(actionIcon("close"));
    close.setAttribute("aria-label","关闭");close.title="关闭";
    zoom.disabled=save.disabled=true;
    bar.append(info,zoom,save,close);
    const stage=label("div","","picture-stage"),loading=label("div","","picture-loading");
    loading.setAttribute("role","status");
    loading.append(actionIcon("spinner","spinner"),label("span","正在读取原图…","sr-only"));
    // Use the same frame for fit and 1:1, even after a resize or orientation change.
    function aspect(img){
      panel.style.setProperty("--picture-ratio",img.naturalWidth/img.naturalHeight);
    }
    if(thumbnail?.naturalHeight){
      aspect(thumbnail);
      const copy=thumbnail.cloneNode();
      copy.alt="";copy.className="picture-placeholder";stage.append(copy);
    }
    stage.append(loading);panel.append(bar,stage);document.body.append(panel);
    let original;
    const active=()=>viewer===panel&&panel.open&&canWrite;
    panel.addEventListener("close",()=>{panel.remove();viewer=null},{once:true});
    close.onclick=()=>panel.close();
    // Require both ends of the gesture outside, so a scroll cannot dismiss the viewer.
    const outside=e=>{
      if(e.target!==panel)return false;
      const r=panel.getBoundingClientRect();
      return e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom;
    };
    let backdrop=false;
    panel.onpointerdown=e=>{backdrop=outside(e)};
    panel.onclick=e=>{if(backdrop&&outside(e))panel.close()};
    save.onclick=()=>{if(original)download(original,file.name);else{panel.close();open({...file,kind:"file"})}};
    panel.showModal();
    try{
      original=await getBlob(file,active);
      const img=new Image();
      img.alt=alt;img.src=await imageSource(original,file.mime);
      await img.decode();
      if(!active())return;
      aspect(img);
      panel.style.setProperty("--picture-width",img.naturalWidth+"px");
      details.replaceChildren(img.naturalWidth+" × "+img.naturalHeight,label("span","  ·  "+size));
      details.title=details.textContent;
      zoom.disabled=false;
      img.onclick=zoom.onclick=e=>{
        const box=img.getBoundingClientRect();
        const x=e.target===img?(e.clientX-box.left)/box.width:.5;
        const y=e.target===img?(e.clientY-box.top)/box.height:.5;
        const actual=stage.classList.toggle("actual");
        zoomLabel(actual);stage.tabIndex=actual?0:-1;
        // Keep the point tapped on the photograph in view at full resolution.
        stage.scrollLeft=actual?x*img.naturalWidth-stage.clientWidth/2:0;
        stage.scrollTop=actual?y*img.naturalHeight-stage.clientHeight/2:0;
      };
      stage.replaceChildren(img);
    }catch{
      if(active())stage.replaceChildren(label("p","原图暂时无法显示，可尝试保存后查看。"));
    }finally{save.disabled=false}
  }
  async function preview(button){
    const {file,alt}=button.resource;
    const active=()=>button.isConnected&&canWrite;
    if(!active()||!view)return;
    const img=new Image();
    try{
      let src=previews.get(file.id);
      if(!src){
        const blob=await getBlob({id:file.id+"-thumb",size:file.previewSize},active);
        src=await imageSource(blob,"image/png");
        if(!active())return;
        if(previews.size>=16)previews.delete(previews.keys().next().value);
        previews.set(file.id,src);
      }
      img.alt=alt;img.src=src;
      await img.decode();
      if(!active())return;
      const atEnd=list.scrollHeight-list.clientHeight-list.scrollTop<95;
      button.replaceChildren(img);
      if(atEnd)list.scrollTop=list.scrollHeight;
    }catch{
      if(active())button.textContent="查看原图 · "+file.name;
    }
  }
  function replyResource(file,asImage,caption){
    const alt=caption||file.name;
    if(!canWrite)return document.createTextNode(alt);
    const button=document.createElement("button");
    button.type="button";
    if(asImage&&file.previewSize>0&&file.previewSize<=1048576&&/^image\/(png|jpeg|webp)$/.test(file.mime)){
      button.className="reply-picture";
      button.setAttribute("aria-label","查看原图 · "+alt);
      button.setAttribute("aria-haspopup","dialog");
      button.title=file.name;button.textContent=alt;
      button.onclick=()=>enlarge(file,alt,button.querySelector("img"));
      button.resource={file,alt};
      if(typeof IntersectionObserver==="function"){
        watch??=new IntersectionObserver(entries=>{
          for(const entry of entries)if(entry.isIntersecting){
            watch?.unobserve(entry.target);preview(entry.target);
          }
        },{root:list,rootMargin:"320px"});
        watch.observe(button);
      }else queueMicrotask(()=>preview(button));
    }else{
      button.className="reply-download";
      button.title="下载 "+file.name;
      button.append(actionIcon(fileIconName(file.name),"sent-icon"),label("bdi",alt),label("small","下载"));
      button.onclick=async()=>{
        button.disabled=true;
        try{await open({...file,kind:"file"})}finally{button.disabled=false}
      };
    }
    return button;
  }
  function download(blob,name){
    const link=document.createElement("a"),url=URL.createObjectURL(blob);
    link.download=name;link.href=url;link.hidden=true;
    document.body.append(link);link.click();link.remove();
    setTimeout(()=>URL.revokeObjectURL(url),60000);
  }
  async function getBlob(part,active=()=>retrieving===part){
    if(part.uid){
      const blob=part.blob||await part.ready;
      if(!blob)throw Error("无法准备录音。");
      return blob;
    }
    const key=id,binding=view.binding,pieces=[];
    let offset=0;
    do{
      if(id!==key||view?.binding!==binding||!active())throw Error();
      const data=await request(key,binding,"web-media",{asset:part.id,offset});
      if(id!==key||view?.binding!==binding||!active()||data.offset!==offset||data.size!==part.size)throw Error();
      const raw=atob(data.data);
      if(raw.length!==Math.min(block,part.size-offset))throw Error();
      const bytes=new Uint8Array(raw.length);
      for(let i=0;i<bytes.length;i++)bytes[i]=raw.charCodeAt(i);
      pieces.push(new Blob([bytes]));offset+=bytes.length;
    }while(offset<part.size);
    return new Blob(pieces,{type:part.kind==="voice"?"audio/wav":"application/octet-stream"});
  }
  function updateChip(chip){
    if(!chip.dataset.audio)return;
    const current=player?.key===chip.dataset.audio;
    const glyph=current?(player.busy?"spinner":player.audio.paused?"play":"pause"):"play";
    const svg=chip.querySelector("svg");
    svg.querySelector("use").setAttribute("href","#rw-"+glyph);
    svg.classList.toggle("spinner",glyph==="spinner");
    chip.setAttribute("aria-label",(glyph==="pause"?"暂停":glyph==="spinner"?"读取":"播放")+" · "+chip.querySelector("bdi").textContent);
  }
  function redraw(){for(const chip of room.querySelectorAll("[data-audio]"))updateChip(chip)}
  function silence(){
    retrieving=null;
    if(!player)return;
    const old=player;player=null;
    old.audio.pause();old.audio.removeAttribute("src");old.audio.load();
    if(old.url)URL.revokeObjectURL(old.url);
    redraw();
  }
  async function open(part){
    if(rec||!canWrite||!view||posting||retrieving)return;
    const key=part.uid||part.id;
    if(part.kind==="voice"&&player?.key===key){
      const a=player.audio;
      if(a.paused)a.play().catch(()=>notify("无法播放，请再点一次语音条。"));else a.pause();
      return;
    }
    silence();retrieving=part;
    try{
      if(part.kind==="file"){
        const blob=await getBlob(part);
        if(retrieving!==part)return;
        download(blob,part.name);
        return;
      }
      const audio=new Audio();
      const state=player={key,local:!!part.uid,audio,busy:true};
      audio.onplay=audio.onpause=audio.onended=redraw;
      // Prime the same media element in the tap gesture while the original
      // recording is downloaded. iOS may reject a new player after an await.
      if(!part.blob){
        state.url=URL.createObjectURL(new Blob([header(400,rate),new Uint8Array(800)],{type:"audio/wav"}));
        audio.src=state.url;audio.play().catch(()=>{});
      }
      redraw();
      const blob=part.blob||await getBlob(part);
      if(retrieving!==part||state!==player)return;
      if(state.url)URL.revokeObjectURL(state.url);
      state.url=URL.createObjectURL(blob);audio.src=state.url;state.busy=false;
      audio.onerror=()=>{if(player===state){silence();notify("原音播放失败，请重试。")}};
      audio.play().catch(()=>{if(player===state){redraw();notify("语音已就绪，请轻点播放。")}});
      redraw();
    }catch(error){
      if(retrieving===part){silence();notify(problemsByError(error)||"读取失败，请检查连接后重试。")}
    }finally{if(retrieving===part)retrieving=null}
  }
  function problemsByError(err){return Object.values(problems).includes(err.message)?err.message:""}
  function bind(chip,p,editable){
    if(!p.uid&&(!p.id||!canWrite))return;
    if(editable){
      chip.dataset.part=p.uid;
      chip.contentEditable="false";
      const remove=label("button","","drop-part");
      remove.type="button";
      remove.setAttribute("aria-label","移除"+(p.kind==="voice"?"语音":p.name));
      remove.append(actionIcon("close"));
      remove.addEventListener("mousedown",e=>e.preventDefault());
      remove.addEventListener("click",e=>{e.stopPropagation();if(!rec&&!input.disabled)erase(p.uid)});
      chip.append(remove);
    }
    if(p.kind==="voice"){
      chip.dataset.audio=p.uid||p.id;
      updateChip(chip);
    }
    if(p.kind==="voice"||!editable){
      chip.tabIndex=0;
      chip.setAttribute("role","button");
      if(p.kind==="file")chip.setAttribute("aria-label","另存附件 · "+p.name);
      chip.addEventListener("click",()=>open(p));
      chip.addEventListener("keydown",e=>{
        if(e.target===chip&&(e.key==="Enter"||e.key===" ")){e.preventDefault();open(p)}
      });
    }
  }
  function retry(row,turn,current){
    if(turn.phase!=="retry")return;
    const status=label("div","语音未处理完成","voice-retry");
    if(current&&canWrite){
      const b=label("button","重试语音转录");
      b.type="button";b.dataset.turn=turn.id;
      b.addEventListener("click",()=>{
        if(b.disabled||posting||!view||rec||!canWrite)return;
        b.disabled=true;
        sync({op:"web-retry",binding:view.binding,turn:turn.id});
      });
      status.append(b);
    }
    row.append(status);
  }
  async function upload(packet,parts,current){
    silence();
    const key=id,{binding,request:nonce}=packet;
    const total=parts.reduce((n,p)=>n+(p.size||0),0);
    let done=0;
    try{
      packet.parts=parts.map(({kind,text,name,size})=>kind==="text"?{kind,text}:{kind,name,size});
      for(let i=0;i<parts.length;i++){
        const p=parts[i];
        if(p.kind==="text")continue;
        const blob=p.blob||await p.ready;
        if(!blob||blob.size!==p.size)throw Error();
        for(let offset=0;offset<blob.size||offset===0;offset+=block){
          const data=new Uint8Array(await blob.slice(offset,offset+block).arrayBuffer());
          if(!current())throw Error();
          let bytes="";
          for(let j=0;j<data.length;j+=8192)bytes+=String.fromCharCode(...data.subarray(j,j+8192));
          const ack=await request(key,binding,"web-block",{request:nonce,position:i+1,kind:p.kind,size:p.size,offset,data:btoa(bytes)});
          if(!current())throw Error();
          if(ack.received)return;
          if(ack.next!==offset+data.length)throw Error();
          done+=data.length;
          if(total>block)note.textContent=progress="上传 "+Math.floor(100*done/total)+"%";
        }
      }
    }catch(e){
      request(key,binding,"web-discard",{request:nonce}).catch(()=>{});
      throw Error(problemsByError(e)||"上传中断，草稿已保留。请检查连接后重试。");
    }finally{if(current()){progress="";note.textContent=""}}
  }
  function update(){
    const disabled=input.disabled||!!rec;
    add.disabled=mic.disabled=disabled;
    if(!box.hidden&&box.contentEditable!==String(!disabled))box.contentEditable=String(!disabled);
    if(rec)input.disabled=true;
    for(const b of box.querySelectorAll(".drop-part"))b.disabled=disabled;
    if(rec||(!box.hidden&&input.value.length>8000))send.disabled=true;
    meter.closest(".writebox").classList.toggle("recording",!!rec);
    if(progress)note.textContent=progress;
    if(issue===secureMessage){
      const secure=el("install-secure")?.querySelector("a");
      if(secure){const link=secure.cloneNode(true);link.textContent="打开 HTTPS 对话";warn.append(" ",link)}
    }
    for(const b of list.querySelectorAll("[data-turn]"))b.disabled=!!posting||!target?.group.ready||!canWrite||!view||!!rec;
    if(!canWrite){resetPreviews(true);if(player||retrieving)silence()}
    if(canWrite===false&&rec)finish(true,true);
  }
  function leave(){
    resetPreviews(true);
    if(rec)finish(true,true);
    choosing=null;progress="";silence();
  }
  return {snapshot,restore,bind,retry,upload,update,leave,box,replyResource,resetPreviews,
    hasParts:()=>!box.hidden&&local.size>0,
    clear:()=>{silence();restore(null)}};
}
