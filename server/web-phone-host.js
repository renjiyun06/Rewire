// Host reads are independent of chat selection, drafts and the call queue.
function createHostPage(){
  const sheet=el("host-dialog"),body=el("host-body"),state=el("host-state"),version=el("host-version");
  const note=el("host-note"),resources=el("host-resources");
  const charts=el("host-charts"),disks=el("host-disks"),quota=el("host-quota");
  const links=[el("phone-host-open"),el("sheet-host-open")];
  let page=null;
  const chat=room.querySelector(".conversation");
  if(!handset){
    // Desktop uses an in-place page. Keep the picker usable and the chat mounted.
    chat.append(sheet);
    el("host-foot").hidden=false;
    sheet.querySelector(".sheet-head").append(sheet.querySelector(".host-identity"));
    el("host-back").addEventListener("click",close);
  }
  function selectHost(){
    if(handset)return;
    for(const link of picker.querySelectorAll("[data-owner],[data-host]")){
      if((link.dataset.owner||link.dataset.host)===page?.id)link.setAttribute("aria-current","page");
      else link.removeAttribute("aria-current");
    }
  }
  function switchPage(active){
    room.classList.toggle("viewing-host",active);
    for(const node of chat.children)if(node!==sheet)node.inert=active;
    selectHost();
    progress.update();
  }

  function capacity([used,total]){
    const unit=total>=2**40?["TB",2**40]:total>=2**30?["GB",2**30]:["MB",2**20];
    const fmt=n=>n>0&&n/unit[1]<.05?"<0.1":String(Number((n/unit[1]).toFixed(1)));
    return fmt(used)+" / "+fmt(total)+" "+unit[0];
  }
  function row(...items){
    const line=label("div","","host-row");
    line.append(...items);
    return line;
  }
  function bar(percent){
    const track=label("div","","host-bar"),fill=label("span","");
    track.setAttribute("aria-hidden","true");
    if(percent>0)fill.style.minWidth="2px";
    fill.style.width=percent+"%";track.append(fill);
    return track;
  }
  function disk(name,usage){
    const block=document.createElement("div"),line=row(label("span",name));
    block.append(line);
    if(!usage?.[1]){
      line.append(label("span",usage&&name==="交换区"?"未启用":"暂不可用","host-detail"));
    }else{
      const pct=100*usage[0]/usage[1];
      line.append(label("span",capacity(usage)),label("strong",Math.round(pct)+"%"));
      block.append(bar(pct));
    }
    return block;
  }
  function chart(name,values,space){
    const latest=values.at(-1),figure=latest==null?"—":latest+"%";
    const block=document.createElement("div");
    block.append(row(label("strong",name),label("strong",figure)));
    const svg=document.createElementNS("http://www.w3.org/2000/svg","svg");
    svg.setAttribute("class","art");svg.setAttribute("viewBox","0 0 188 98");
    svg.setAttribute("preserveAspectRatio","none");svg.setAttribute("aria-hidden","true");
    function draw(tag,attrs){
      const item=document.createElementNS(svg.namespaceURI,tag);
      for(const [key,value] of Object.entries(attrs))item.setAttribute(key,value);
      svg.append(item);
    }
    for(let i=0;i<=4;i++)draw("path",{d:"M4 "+(4+i*22.5)+"H184",stroke:"var(--edge)",
      "stroke-dasharray":i===4?"none":"3 3","vector-effect":"non-scaling-stroke"});
    // Match the desktop's 31 right-aligned samples. Missing values split the curve.
    let segment=[];
    values.forEach((value,i)=>{
      if(value==null)return;
      const x=184-6*(values.length-1-i),y=94-.9*value;
      segment.push([x,y]);
      if(values[i+1]!=null)return;
      if(segment.length>1){
        const path="M"+segment.join("L");
        draw("path",{d:path+"V94H"+segment[0][0]+"Z",fill:"currentColor",opacity:.11});
        draw("path",{d:path,fill:"none",stroke:"currentColor","stroke-width":1.6,
          "stroke-linejoin":"round","vector-effect":"non-scaling-stroke"});
      }
      draw("circle",{cx:x,cy:y,r:i===values.length-1?3:1.5,fill:"currentColor"});
      segment=[];
    });
    block.append(svg);
    if(space?.[1]){
      const size=label("span",capacity(space),"host-detail");
      if(handset)block.append(size);else block.firstChild.lastChild.before(size);
    }
    return block;
  }
  function time(seconds,date=false){
    const d=new Date(seconds*1000),pad=n=>String(n).padStart(2,"0");
    return (date?pad(d.getMonth()+1)+" 月 "+pad(d.getDate())+" 日 ":"")+pad(d.getHours())+":"+pad(d.getMinutes());
  }
  function allowance(q){
    const title=row(label("strong","Codex 周额度"));
    if(q.tag)title.append(label("span","账号 "+q.tag,"host-detail"));
    if(q.remaining==null){
      const info={loading:"正在读取额度…",loggedout:"Codex 尚未登录",other:"当前登录方式未提供周额度",chatgpt:"当前账号未提供周额度"};
      quota.replaceChildren(title,label("span",info[q.state]||"暂时无法读取额度"));
      return;
    }
    title.append(label("strong","剩余 "+q.remaining+"%"));
    const reset=q.reset==null?"重置时间未提供":time(q.reset,true)+" 重置";
    const updated=q.updated==null?"":time(q.updated);
    const detail=q.state==="stale"?"刷新失败"+(updated?" · "+updated+" 的数据":""):updated&&updated+" 更新";
    const line=row(label("span",reset),label("span",detail));
    line.classList.add("host-detail");
    quota.replaceChildren(title,bar(q.remaining),line);
  }
  function render(frame,agentVersion){
    const {os,history,memory,swap,volumes}=frame;
    if(!["linux","windows"].includes(os)||!history.length||history.length>31||volumes.length>10)throw Error();
    const scroll=body.scrollTop;
    charts.replaceChildren(chart("CPU",history.map(p=>p[0])),chart("内存",history.map(p=>p[1]),memory));
    const list=[];
    if(!volumes.some(v=>v[0]==="system"))list.push(disk("系统盘"));
    if(os==="linux")list.push(disk("交换区",swap));
    let n=0;
    for(const [role,space] of volumes)
      list.push(disk(role==="system"?"系统盘":role==="work"?"工作区磁盘":"数据盘 "+(++n),space));
    disks.replaceChildren(...list);
    allowance(frame.quota);
    const system=os==="linux"?"Linux":"Windows";
    version.textContent=system+" · "+(agentVersion?"代理 v"+agentVersion:"代理版本未知");
    state.toggleAttribute("data-online",true);
    if(state.textContent!=="在线")state.textContent="在线";
    note.hidden=true;resources.hidden=false;
    body.scrollTop=scroll;
  }
  function message(status,text,agentVersion){
    state.removeAttribute("data-online");
    if(state.textContent!==status)state.textContent=status;
    version.textContent=agentVersion?"代理 v"+agentVersion:"";
    resources.hidden=true;note.hidden=false;note.textContent=text;
    charts.replaceChildren();disks.replaceChildren();quota.replaceChildren();
  }

  function stop(){
    if(!page)return;
    clearTimeout(page.timer);page.request?.abort();page.request=null;
  }
  async function read(p){
    const request=p.request=new AbortController(),start=performance.now();
    const deadline=setTimeout(()=>request.abort(),5000);
    let delay=2000;
    try{
      const res=await sessionFetch({method:"POST",cache:"no-store",signal:request.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1","X-Rewire-Session":p.id,"Content-Type":"application/json"},
        body:JSON.stringify({op:"web-host"})});
      const data=res.status===403?{reason:"restricted"}:await res.json();
      if(p.request!==request||!sheet.open)return;
      if(data.reason==="restricted"){
        message("仅查看会话","此设备没有查看主机资源的权限。");delay=0;
      }else if(data.reason==="host-offline"){
        message("离线","主机重新连接后会自动刷新。");delay=5000;
      }else if(data.reason==="host-legacy"&&data.id===p.id){
        message("暂不支持","查看主机状态需要 0.23.0 或更高版本的代理。",data.agentVersion);delay=15000;
      }else if(res.ok&&data.ok&&data.id===p.id){
        render(data.frame,data.agentVersion);
      }else throw Error();
    }catch{
      if(p.request===request&&sheet.open)message("暂不可用","主机未及时响应，正在重试。");
    }finally{
      clearTimeout(deadline);
      if(p.request===request){
        p.request=null;
        if(delay&&sheet.open&&!document.hidden)
          p.timer=setTimeout(()=>read(p),Math.max(500,delay-(performance.now()-start)));
      }
    }
  }
  function refresh(){
    if(!page||!sheet.open||document.hidden)return;
    const group=groups.find(g=>hostId(g)===page.id);
    if(group){
      const name=headerAgent(group);
      if(el("host-name").textContent!==name)el("host-name").textContent=name;
    }
    const key=JSON.stringify([canWrite,!!group,group?.createBinding,group?.ready]);
    if(page.key===key)return;
    stop();page.key=key;
    if(!canWrite)return message("仅查看会话","此设备没有查看主机资源的权限。");
    if(!group)return message("离线","主机重新连接后会自动刷新。");
    message("","正在读取主机状态…");read(page);
  }
  function show(id){
    if(!id||page?.id===id||!groups.some(g=>hostId(g)===id))return;
    projects.preview.close();direct?.leave();
    stop();
    page={id};
    if(handset)sheet.showModal();
    else{
      closePanel();
      if(singleColumn())toggle(false);
      media.leave();
      switchPage(true);
      if(!sheet.open)sheet.show();
      el("host-title").focus({preventScroll:true});
    }
    body.scrollTop=0;refresh();
  }
  function close(){
    if(!page)return;
    stop();page=null;
    sheet.close();el("host-name").textContent="";message("","");
    if(!handset){
      switchPage(false);
      title.focus({preventScroll:true});
    }
  }
  function hide(){
    if(page){stop();page.key=null;message("","正在读取主机状态…")}
  }
  function update(){
    if(!handset){if(page){selectHost();refresh()}return}
    for(const link of links){
      link.disabled=!view||view.id!==id||!hostId(target?.group);
      if(link.disabled)link.removeAttribute("aria-label");
      else link.setAttribute("aria-label","查看主机状态 · "+agentTitle(target.group));
    }
    refresh();
  }
  for(const link of links)link.addEventListener("click",()=>show(hostId(target?.group)));
  el("host-close").addEventListener("click",close);
  sheet.addEventListener("cancel",e=>{e.preventDefault();close()});
  onBackdrop(sheet,close);
  document.addEventListener("visibilitychange",()=>document.hidden?hide():refresh());
  window.addEventListener("pagehide",hide);
  window.addEventListener("pageshow",refresh);
  return {show,update,close};
}
