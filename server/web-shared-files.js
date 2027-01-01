// Only the desktop owner workspace mounts this control. Uploads do not select
// a session or modify its draft. Closing the dialog leaves the transfer running.
function mountSharedFiles(){
  const launch=label("button","","shared-launch"),panel=label("dialog","");
  launch.type="button";launch.id="shared-open";
  launch.setAttribute("aria-haspopup","dialog");launch.setAttribute("aria-controls","shared-files");
  const badge=label("span","");
  launch.append(sessionIcon("cloud"),label("span","共享文件"),badge);
  el("picker").querySelector(".overview-bar").after(launch);
  panel.id="shared-files";panel.setAttribute("aria-labelledby","shared-title");
  panel.innerHTML=`
    <header>
      <h2 id="shared-title">共享文件</h2>
      <button type="button" id="shared-add" disabled>上传文件</button>
      <input type="file" id="shared-pick" multiple hidden>
      <button type="button" class="icon-button" id="shared-close" aria-label="关闭共享文件"></button>
    </header>
    <p class="shared-guide">各主机的会话都能列出和取用这里的文件。直接说文件名或要求取回全部，同名时可复制引用。</p>
    <div class="shared-tools">
      <label><input type="search" id="shared-search" aria-label="搜索共享文件" placeholder="搜索文件名或编号" autocomplete="off"></label>
      <button type="button" class="icon-button" id="shared-refresh" aria-label="刷新共享文件" data-tip="刷新"></button>
      <span id="shared-count"></span>
    </div>
    <div id="shared-transfer" hidden>
      <span></span><strong></strong><button type="button" id="shared-cancel">取消上传</button>
      <progress max="1" value="0" aria-label="上传进度"></progress>
    </div>
    <p id="shared-feedback" role="status"></p>
    <input id="shared-manual" aria-label="手动复制文件引用" readonly hidden>
    <div id="shared-list" role="list" aria-label="已上传文件"></div>
    <footer><span id="shared-limit"></span><span id="shared-usage"></span></footer>
    <div class="shared-drop" hidden>松开以上传到共享文件</div>`;
  document.body.append(panel);
  const pick=el("shared-pick"),add=el("shared-add"),refresh=el("shared-refresh");
  const search=el("shared-search"),rows=el("shared-list"),feedback=el("shared-feedback");
  const manual=el("shared-manual"),transfer=el("shared-transfer"),cancel=el("shared-cancel");
  const drop=panel.querySelector(".shared-drop"),progress=transfer.querySelector("progress");
  add.prepend(actionIcon("upload"));el("shared-close").append(actionIcon("close"));
  search.before(actionIcon("search"));refresh.append(actionIcon("reset"));
  let state,loading=false,upload=null,deleting=false;
  const date=new Intl.DateTimeFormat("zh-CN",{year:"numeric",month:"2-digit",day:"2-digit",hour:"2-digit",minute:"2-digit",hour12:false});
  function sizeText(bytes){
    const i=bytes?Math.min(3,Math.floor(Math.log(bytes)/Math.log(1024))):0;
    return Number((bytes/1024**i).toFixed(1))+" "+["B","KiB","MiB","GiB"][i];
  }
  function report(text,error=false){
    manual.hidden=true;
    feedback.textContent=text;feedback.classList.toggle("error",error);
  }
  function syncControls(){
    const busy=!!upload||deleting||loading;
    refresh.disabled=busy;add.disabled=busy||!state;
    for(const b of rows.querySelectorAll(".shared-delete"))b.disabled=busy;
    transfer.hidden=!upload;
  }
  async function post(data,headers={},signal){
    const binary=data instanceof Blob;
    const res=await fetch("/",{method:"POST",credentials:"same-origin",cache:"no-store",signal,
      headers:{"X-Rewire":"shared-files-v1","Content-Type":binary?"application/octet-stream":"application/json",...headers},
      body:binary?data:JSON.stringify(data)});
    if(res.status===401)window.dispatchEvent(new Event("rewire-sign-in"));
    if(!res.ok){
      const err=Error(({400:"文件名或请求无效。",401:"请重新登录。",403:"当前账号或设备无权使用共享文件。",
        404:"文件已删除或上传已过期，请刷新。",409:"上传进度不一致，请重新上传。",413:"文件超过单个文件上限。",
        507:"存储空间或文件数量已达上限，请先清理。"})[res.status]||"服务暂时不可用，请重试。");
      err.status=res.status;throw err;
    }
    return res.status===204?null:res.json();
  }
  function reason(err){return err.status?err.message:"连接中断，请检查网络并刷新文件列表。"}
  async function copy(item){
    const ref="rwfile:"+item.id;
    try{
      await navigator.clipboard.writeText(ref);
      report("已复制「"+item.name+"」的引用，粘贴到目标会话即可。");
    }catch{
      report("浏览器未允许自动复制，请复制下方选中的引用。");
      manual.hidden=false;manual.value=ref;manual.focus();manual.select();
    }
  }
  async function remove(item){
    if(deleting||loading||upload||!confirm("删除共享文件「"+item.name+"」（"+item.id.slice(0,8)+"）？\n所有会话将无法再用该引用取件。已下载的副本会保留。"))return;
    deleting=true;syncControls();
    try{
      await post({op:"delete",id:item.id});
      report("已删除「"+item.name+"」。");
      await reload();
    }catch(err){report(reason(err),true)}
    finally{deleting=false;syncControls()}
  }
  function render(){
    if(!state)return;
    const q=search.value.trim().toLowerCase().replace(/^rwfile:/,"");
    const matches=state.files.filter(item=>item.name.toLowerCase().includes(q)||item.id.includes(q));
    el("shared-count").textContent=(q?matches.length+" / ":"")+state.files.length+" 个文件";
    el("shared-usage").textContent="已用 "+sizeText(state.used)+" / "+sizeText(state.capacity);
    el("shared-limit").textContent="单文件上限 "+sizeText(state.maxFile)+" · 手动清理";
    const content=document.createDocumentFragment();
    if(!matches.length){
      const empty=label("div","","shared-empty");
      empty.append(q?actionIcon("search"):sessionIcon("cloud"),
        label("strong",q?"没有匹配的文件":"拖放文件到这里"),
        label("span",q?"试试其他文件名或编号":"也可以点击「上传文件」选择一个或多个文件"));
      content.append(empty);
    }
    for(const item of matches){
      const row=label("div","","shared-item"),info=label("div","","shared-info");
      row.setAttribute("role","listitem");
      const name=label("b",item.name);name.title=item.name;name.dir="auto";
      const meta=label("span",sizeText(item.size)+"  ·  "+date.format(item.created*1000)+"  ·  "+item.id.slice(0,8));
      meta.title=item.id;info.append(name,meta);
      const ref=label("button","复制引用","shared-copy"),download=label("a","","icon-button");
      const del=label("button","删除","shared-delete");
      ref.type=del.type="button";ref.addEventListener("click",()=>copy(item));
      del.addEventListener("click",()=>remove(item));
      download.href="/?shared-file="+encodeURIComponent(item.id);download.download=item.name;
      download.setAttribute("aria-label","下载 "+item.name);download.dataset.tip="下载原件";
      download.append(actionIcon("download"));
      row.append(fileTypeIcon(item.name,"shared-icon"),info,ref,download,del);content.append(row);
    }
    rows.replaceChildren(content);syncControls();
  }
  async function reload(){
    if(loading)return;
    loading=true;syncControls();
    if(!state)report("正在读取文件列表…");
    try{
      state=await post({op:"list"});
      state.files.sort((a,b)=>b.created-a.created||b.id.localeCompare(a.id));
      if(feedback.textContent==="正在读取文件列表…")report("");
      render();
    }catch(err){report(reason(err),true)}
    finally{loading=false;syncControls()}
  }
  async function sendFile(file,signal){
    if(file.size>state.maxFile)throw Object.assign(Error("单文件上限为 "+sizeText(state.maxFile)+"。"),{status:413});
    const {id,chunk}=await post({op:"begin",name:file.name,size:file.size},{},signal);
    try{
      for(let offset=0;offset<file.size;){
        const part=file.slice(offset,offset+chunk);
        const headers={"X-Rewire-File":id,"X-Rewire-Offset":String(offset)};
        let ack;
        try{ack=await post(part,headers,signal)}
        catch(err){
          if(signal.aborted||err.status)throw err;
          ack=await post(part,headers,signal);
        }
        if(ack.offset!==offset+part.size)throw Error();
        offset=ack.offset;progress.value=offset/file.size;
        badge.textContent=transfer.querySelector("strong").textContent=Math.floor(progress.value*100)+"%";
      }
      cancel.disabled=true;
      await post({op:"finish",id},{},signal);
    }catch(err){
      await post({op:"cancel",id}).catch(()=>{});
      throw err;
    }
  }
  async function uploadFiles(files){
    if(!files.length||add.disabled)return;
    upload=new AbortController();syncControls();report("");search.value="";
    let done=0;
    try{
      for(const file of files){
        cancel.disabled=false;progress.value=0;
        transfer.querySelector("span").textContent=(done+1)+" / "+files.length+"  "+file.name;
        badge.textContent=transfer.querySelector("strong").textContent="0%";
        await sendFile(file,upload.signal);done++;
      }
      report("已上传 "+done+" 个文件。");
    }catch(err){
      report(upload.signal.aborted?"已取消上传，已完成 "+done+" 个文件。":
        "「"+files[done].name+"」上传失败。"+reason(err)+" 本批已完成 "+done+" 个文件。",!upload.signal.aborted);
    }finally{
      badge.textContent="";upload=null;transfer.hidden=true;
      await reload();rows.scrollTop=0;
    }
  }
  launch.addEventListener("click",()=>{
    overview.close();panel.showModal();
    if(!upload&&!deleting){search.value="";reload()}
  });
  el("shared-close").addEventListener("click",()=>panel.close());
  panel.addEventListener("close",()=>{drop.hidden=true;scheduleReads()});
  refresh.addEventListener("click",()=>{report("");reload()});
  search.addEventListener("input",()=>{render();rows.scrollTop=0});
  add.addEventListener("click",()=>pick.click());
  pick.addEventListener("change",()=>{const files=Array.from(pick.files);pick.value="";uploadFiles(files)});
  cancel.addEventListener("click",()=>{cancel.disabled=true;upload?.abort()});
  panel.addEventListener("dragover",event=>{
    if(!event.dataTransfer.types.includes("Files"))return;
    event.preventDefault();drop.hidden=add.disabled;
    event.dataTransfer.dropEffect=add.disabled?"none":"copy";
  });
  panel.addEventListener("dragleave",event=>{if(!panel.contains(event.relatedTarget))drop.hidden=true});
  panel.addEventListener("drop",event=>{
    event.preventDefault();drop.hidden=true;uploadFiles(Array.from(event.dataTransfer.files));
  });
}
