const activityGlyph={read:"file",edit:"edit",search:"search",command:"shell",tool:"tool",note:"note",plan:"plan",context:"context",think:"brain"};
const activityGroup={read:"读取",edit:"修改文件",search:"搜索",command:"执行命令",tool:"调用工具"};
// Web clients only receive remote summaries for the selected call.
function createActivity(){
  const row=el("phone-progress"),toggle=el("phone-progress-toggle"),title=el("phone-headline");
  const clock=el("phone-elapsed"),steps=el("phone-steps"),latest=el("phone-latest");
  const glyph=activityGlyph,group=activityGroup;
  const expanded=new Set();
  let live=null,buttonKey="",headlineKey="",nextTitle=0,roll,following=true;

  function duration(ms){
    if(!ms)return "—";
    if(ms<100)return "< 0.1 秒";
    if(ms<60000)return Math.round(ms/100)/10+" 秒";
    return Math.floor(ms/60000)+" 分 "+Math.floor(ms/1000)%60+" 秒";
  }
  function time(ms){
    const secs=Math.floor(ms/1000),pad=n=>String(n).padStart(2,"0");
    return (secs>=3600?Math.floor(secs/3600)+":":"")+pad(Math.floor(secs/60)%60)+":"+pad(secs%60);
  }
  function headline(step,opening=false){
    const [seq,kind,status,text]=step||[];
    const failed=status==="failed";
    const name=opening?"执行中":failed?"失败 · "+text:text||(live.running?"正在处理…":"正在等待执行…");
    const key=JSON.stringify([seq,kind,failed,name]);
    if(headlineKey===key)return;
    headlineKey=key;
    const item=label("span","","step-title"),old=title.lastElementChild;
    if(kind)item.append(actionIcon(failed?"warn":glyph[kind],failed?"warning-icon":""));
    item.append(label("span",name));item.title=name;
    title.replaceChildren(item);
    if(seq&&old&&Number(old.dataset.seq)<seq&&!matchMedia("(prefers-reduced-motion: reduce)").matches){
      old.setAttribute("aria-hidden","true");
      title.prepend(old);
      old.classList.add("step-out");item.classList.add("step-in");
      old.addEventListener("animationend",()=>old.remove(),{once:true});
    }
    if(seq)item.dataset.seq=seq;
  }
  function advance(){
    clearTimeout(roll);
    if(!live||!steps.hidden)return;
    // Like the desktop strip, catch up in order without replaying a long burst.
    const {rows,total}=live;
    const now=performance.now();
    if(live.seq===null)live.seq=total;
    else if(live.seq<total&&now>=nextTitle){
      live.seq=Math.max(live.seq+1,total-3);
      nextTitle=now+480;
    }
    headline(rows.find(s=>s[0]===live.seq)||rows.at(-1));
    if(live.seq<total)roll=setTimeout(advance,Math.max(1,nextTitle-now));
  }
  function track(){
    following=steps.scrollHeight-steps.clientHeight-steps.scrollTop<6;
    latest.hidden=steps.hidden||following;
  }
  function bottom(){
    steps.scrollTop=steps.scrollHeight;
    track();
  }
  // Keep whole rows above the editor when the software keyboard, the draft
  // or the voice recorder changes the available height.
  const compose=activity.closest(".compose");
  function fit(){
    if(steps.hidden||!steps.firstElementChild)return;
    const free=compose.parentElement.clientHeight-compose.offsetHeight+steps.offsetHeight;
    const height=steps.firstElementChild.offsetHeight;
    if(!height)return;
    const reserve=handset?48:room.querySelector(".room-head").offsetHeight+32;
    steps.style.maxHeight=Math.max(1,Math.min(5,Math.floor((free-reserve)/height)))*height+"px";
    if(following)bottom();
  }
  if(typeof ResizeObserver!=="undefined"){
    const observer=new ResizeObserver(fit);
    observer.observe(compose);
    observer.observe(compose.parentElement);
  }
  latest.addEventListener("click",bottom);
  steps.addEventListener("scroll",track,{passive:true});
  function entry([,kind,status,text,start,ms],inset=false){
    const failed=status==="failed",stopped=status==="stopped";
    const name=(failed?"失败 · ":stopped?"已停止 · ":"")+text;
    const line=label("div","","step-row "+status+(inset?" nested":""));
    line.title=name;
    line.append(actionIcon(failed?"warn":stopped?"close":glyph[kind]),label("span",name,"step-name"),
      label("span",duration(ms??live.elapsed-start),"step-duration"));
    if(status==="running"){
      line.dataset.start=start;
      line.append(actionIcon("spinner","spinner"));
    }
    return line;
  }
  function details(anchor){
    const {rows,total}=live,frag=document.createDocumentFragment();
    const top=steps.scrollTop,focus=document.activeElement?.dataset.group;
    if(total>rows.length)frag.append(label("div","较早的活动已省略","step-row omitted"));
    if(!rows.length)frag.append(label("div","正在处理…","step-row"));
    for(let i=0;i<rows.length;){
      const [seq,kind,status]=rows[i],start=i++;
      if(status==="done"&&group[kind]){
        while(i<rows.length&&rows[i][1]===kind&&rows[i][2]==="done")i++;
      }
      if(i-start===1){frag.append(entry(rows[start]));continue}
      const opened=expanded.has(seq),children=rows.slice(start,i);
      const button=label("button","","step-row");
      button.type="button";button.dataset.group=String(seq);
      button.setAttribute("aria-expanded",String(opened));
      button.append(actionIcon(glyph[kind]),label("span",group[kind]+" "+children.length+" 次","step-name"),
        actionIcon(opened?"chevron-down":"chevron-right","step-arrow"),
        label("span",duration(children.reduce((sum,s)=>sum+s[5],0)),"step-duration"));
      frag.append(button);
      if(opened)for(const step of children)frag.append(entry(step,true));
    }
    steps.replaceChildren(frag);
    fit();
    const button=n=>steps.querySelector('[data-group="'+n+'"]');
    if(focus)button(focus)?.focus({preventScroll:true});
    if(anchor)steps.scrollTop=button(anchor).offsetTop;
    else steps.scrollTop=following?steps.scrollHeight:top;
    track();
  }
  steps.addEventListener("click",e=>{
    const button=e.target.closest("[data-group]");
    if(!button||!live)return;
    const seq=Number(button.dataset.group);
    if(!expanded.delete(seq))expanded.add(seq);
    keepBottom(()=>details(seq));
  });
  function fold(){
    steps.hidden=latest.hidden=true;
    steps.replaceChildren();expanded.clear();following=true;
    toggle.setAttribute("aria-expanded","false");
    row.classList.remove("expanded");
  }
  function collapse(){
    if(steps.hidden)return;
    keepBottom(()=>{fold();live.seq=live.total;advance()});
  }
  toggle.addEventListener("click",()=>{
    if(!live?.received)return;
    if(!steps.hidden){collapse();return}
    if(!queue.hidden)expandQueue(false);
    keepBottom(()=>{
      clearTimeout(roll);
      steps.hidden=false;row.classList.add("expanded");
      toggle.setAttribute("aria-expanded","true");
      headline(null,true);details();
    });
  });

  // A concurrent desktop may need a longer suffix. Replace that suffix in full,
  // including operations which were running when the previous frame arrived.
  function merge(w,frame){
    const {after,total,elapsed,rows}=frame;
    const number=n=>Number.isInteger(n)&&n>=0&&n<=0xffffffff;
    if(!number(after)||after>w.after||!number(total)||total<w.total||!number(elapsed)||elapsed<w.elapsed||
        !Array.isArray(rows)||rows.length>512)return false;
    let last=after;
    for(const step of rows){
      if(!Array.isArray(step)||step.length!==6)return false;
      const [seq,kind,status,text,start,ms]=step;
      if(!number(seq)||seq<=last||!Object.hasOwn(glyph,kind)||!["done","running","failed","stopped"].includes(status)||
          typeof text!=="string"||!text||text.length>200||kind==="note"&&text!=="更新进度"||
          !number(start)||start>elapsed||(status==="running"?ms!==null:!number(ms)))return false;
      last=seq;
    }
    if(last!==total)return false;
    const merged=w.rows.filter(s=>s[0]<=after).concat(rows).slice(-512);
    // Heartbeats usually change only elapsed time. Keep the visible rows,
    // including any group being touched or read, in place between changes.
    const changed=w.total!==total||w.rows.length!==merged.length||merged.some((step,i)=>
      step!==w.rows[i]&&step.some((value,j)=>value!==w.rows[i][j]));
    const running=merged.find(s=>s[2]==="running");
    w.after=running?running[0]-1:total;
    w.total=total;w.elapsed=elapsed;w.rows=merged;w.changed=changed;
    for(const seq of expanded)if(seq<merged[0]?.[0])expanded.delete(seq);
    return true;
  }
  async function read(w){
    const ac=w.request=new AbortController(),timeout=setTimeout(()=>ac.abort(),3500);
    let ok=false;
    try{
      const {session,binding,call,stream,after}=w;
      const response=await sessionFetch({method:"POST",cache:"no-store",signal:ac.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1","X-Rewire-Session":session,"Content-Type":"application/json"},
        body:JSON.stringify({op:"web-activity",binding,call,stream,after})});
      const data=await response.json();
      if(live!==w||!response.ok||!data.ok||data.stream!==stream||!merge(w,data.frame))return;
      ok=w.received=true;
      toggle.disabled=false;clock.hidden=false;
      clock.textContent=time(w.elapsed);
      if(steps.hidden)advance();
      else if(w.changed)keepBottom(()=>{track();details()});
      else for(const line of steps.querySelectorAll("[data-start]")){
        line.querySelector(".step-duration").textContent=duration(w.elapsed-Number(line.dataset.start));
      }
    }catch{
      // Activity is optional. The normal chat poll, queue and editor remain usable.
    }finally{
      clearTimeout(timeout);
      if(live===w){
        if(!ok&&w.received){
          keepBottom(fold);clearTimeout(roll);
          w.received=false;toggle.disabled=clock.hidden=true;headline();
        }
        w.timer=setTimeout(()=>read(w),ok?100:900);
      }
    }
  }
  function clear(){
    if(!live)return;
    clearTimeout(roll);clearTimeout(live.timer);
    live.request?.abort();live=null;
    fold();activity.hidden=true;clock.hidden=toggle.disabled=true;
    row.querySelector(".phone-cancel")?.remove();
    buttonKey=headlineKey="";nextTitle=0;title.replaceChildren();
  }
  function update(){
    const c=view?.control,call=c?.currentCall;
    if(document.hidden||room.classList.contains("choosing")||room.classList.contains("viewing-host")||!target?.group.ready||!c?.online||c.paused||
        !call||!["connecting","opening","running"].includes(call.state))return clear();
    const running=call.state==="running",stream=running&&canWrite&&view.activityStream;
    if(!live||live.session!==id||live.binding!==view.binding||live.call!==call.id||live.stream!==stream||live.running!==running){
      clear();
      live={session:id,binding:view.binding,call:call.id,running,stream,rows:[],after:0,total:0,seq:null,elapsed:0};
      activity.hidden=false;toggle.disabled=true;headline();
      if(stream)read(live);
    }
    if(!handset&&!live.received&&Number.isFinite(call.at)){
      clock.hidden=false;
      clock.textContent=time(Math.max(0,Date.now()-call.at*1000));
    }
    const key=JSON.stringify([canWrite,call.canCancel,c.version,posting]);
    if(key!==buttonKey){
      buttonKey=key;
      row.querySelector(".phone-cancel")?.remove();
      const cancel=cancelButton(call);
      if(cancel)row.append(cancel);
    }
  }
  return {update,clear,collapse,fit};
}
