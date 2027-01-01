// Desktop only. The directory supplies live activity, the account supplies
// outstanding result ids. Opening the overview never acknowledges a result.
function createSessionOverview(){
  const titles={active:"进行中",unread:"待看",attention:"需关注"};
  const empty={active:"没有正在处理的任务",unread:"没有待看的回复",attention:"没有需要关注的会话"};
  const bar=label("button","","overview-bar"),panel=label("section","","overview-panel");
  const header=label("div","","overview-title"),dismiss=label("button","","icon-button");
  const body=label("div","","overview-list"),hint=label("p","","overview-note");
  const counters={},flags=new Map(),branches=new Map();
  let jump=null,stamp="",rows,unread={},busy=new Set(),offline=false;
  let polling=false,unavailable=false,offset=0;
  panel.id="session-overview";panel.hidden=true;
  panel.setAttribute("role","dialog");panel.setAttribute("aria-label","会话概览");
  bar.type="button";
  bar.setAttribute("aria-haspopup","dialog");
  bar.setAttribute("aria-controls",panel.id);
  bar.setAttribute("aria-expanded","false");
  bar.addEventListener("click",()=>panel.hidden?open():close(true));
  dismiss.type="button";dismiss.setAttribute("aria-label","关闭会话概览");
  dismiss.append(actionIcon("close"));
  dismiss.addEventListener("click",()=>close(true));
  header.append(label("h2","会话概览"),dismiss);
  hint.hidden=true;panel.append(header,hint,body);
  function glyph(kind,animate=false){
    if(kind==="unread")return label("span","","overview-dot");
    if(kind==="attention")return actionIcon("warn","overview-warning");
    return actionIcon("spinner",animate?"spinner":"overview-active");
  }
  for(const [kind,title] of Object.entries(titles)){
    const counter=label("span","","overview-count");
    counter.dataset.overview=kind;
    counter.append(glyph(kind),label("span",title,"overview-label"),label("b","0"));
    counters[kind]=counter;bar.append(counter);
  }
  el("picker").querySelector(".picker-head").after(bar);
  room.append(panel);

  function position(){
    if(panel.hidden)return;
    const box=bar.getBoundingClientRect();
    if(!box.width){close();return}
    const side=box.right+panel.offsetWidth+16<=innerWidth;
    const x=side?box.right+8:Math.max(8,Math.min(box.left,innerWidth-panel.offsetWidth-8));
    const y=Math.min(side?box.top:box.bottom+4,Math.max(8,innerHeight-220));
    panel.style.left=x+"px";panel.style.top=y+"px";
    panel.style.maxHeight=Math.max(0,innerHeight-y-8)+"px";
  }
  function open(){
    panel.hidden=false;
    bar.setAttribute("aria-expanded","true");
    stamp=JSON.stringify([rows,unavailable,offline]);
    renderPanel();
    body.scrollTop=0;
    dismiss.focus({preventScroll:true});
  }
  function close(refocus=false){
    if(panel.hidden)return;
    bar.setAttribute("aria-expanded","false");
    panel.hidden=true;
    if(refocus)bar.focus({preventScroll:true});
    scheduleReads();
  }
  function outside(event){
    if(!panel.hidden&&!bar.contains(event.target)&&!panel.contains(event.target))close();
  }
  document.addEventListener("pointerdown",outside,true);
  document.addEventListener("focusin",outside);
  document.addEventListener("keydown",event=>{
    if(!panel.hidden&&event.key==="Escape"){
      event.preventDefault();event.stopPropagation();close(true);
    }
  },true);
  window.addEventListener("resize",position);
  new ResizeObserver(position).observe(bar);

  function select(row){
    close();
    if(inArchive){inArchive=false;if(direct)direct.section.hidden=false}
    jump=row.result?{key:row.key,result:row.result}:null;
    choose(row.key,true,true);
  }
  function reveal(){
    if(!jump||jump.key!==id||!view)return;
    const answer=Array.from(list.querySelectorAll("[data-result]")).find(e=>e.dataset.result===jump.result);
    if(!answer)return;
    const box=list.getBoundingClientRect(),rect=answer.getBoundingClientRect();
    if(!box.height||!rect.height)return;
    list.scrollTop+=rect.top-box.top-Math.max(0,(box.height-rect.height)/2);
    jump=null;scheduleReads();
  }
  function renderPanel(){
    const top=body.scrollTop,focus=document.activeElement;
    const bucket=focus.closest("[data-bucket]")?.dataset.bucket,key=focus.dataset.openSession;
    const frag=document.createDocumentFragment();
    let restore;
    hint.hidden=!unavailable&&!offline;
    hint.textContent=offline?"连接中断，正在重连。":"暂时无法更新已读状态，正在重试。";
    for(const kind of ["attention","unread","active"]){
      const section=label("section",""),head=label("h3","");
      section.tabIndex=-1;section.dataset.bucket=kind;
      section.setAttribute("aria-label",titles[kind]);
      head.append(glyph(kind),label("span",titles[kind]),label("span",String(rows[kind].length)));
      section.append(head);frag.append(section);
      if(bucket===kind)restore=section;
      if(!rows[kind].length)section.append(label("p",empty[kind],"overview-empty"));
      for(const row of rows[kind]){
        const line=label("div","","overview-line"),link=label("button","","overview-entry");
        link.type="button";link.dataset.openSession=row.key;
        link.dataset.tip=row.path+" / "+row.name+" · "+row.status;
        link.append(sessionIcon(row.icon),label("span",row.name,"overview-name"),
          label("span",row.status,"overview-status"),label("span",row.path,"overview-path"));
        link.addEventListener("click",()=>select(row));
        if(bucket===kind&&row.key===key)restore=link;
        line.append(link);section.append(line);
        if(row.checkable){
          const done=label("button","已核对","overview-checked");
          done.type="button";done.dataset.tip="已核对会话记录，移除发送待确认提示";
          done.addEventListener("click",()=>{
            const pending=unconfirmed.get(row.key);
            if(!pending||pending.request!==row.checkable||row.key!==id||posting)return;
            pending.checked=true;clearSendWarning();drawPicker();
          });
          line.append(done);
        }
      }
    }
    body.replaceChildren(frag);position();
    body.scrollTop=top;restore?.focus({preventScroll:true});
  }
  function elapsed(at){
    if(!at)return "新回复";
    const mins=Math.floor((Date.now()/1000-at)/60);
    if(mins<1)return "刚刚";
    if(mins<60)return mins+" 分钟前";
    if(mins<1440)return Math.floor(mins/60)+" 小时前";
    return Math.floor(mins/1440)+" 天前";
  }
  function update(){
    rows={active:[],unread:[],attention:[]};
    flags.clear();branches.clear();
    for(const group of groups){
      const owner=hostId(group),outline=group.outline;
      const folders=new Map(outline?.folders.map(f=>[f.id,f.parent]));
      for(const item of group.sessions){
        const key=item.id,folder=outline?.members[key]||"";
        const lost=offline||!group.ready||item.online===false;
        const pending=unconfirmed.get(key);
        const uncertain=pending&&!pending.checked&&!pending.confirmed&&!(posting===true&&key===id);
        const notes=(unread[key]||[]).filter(n=>!readHere.has(n.id));
        const kinds=[];
        function add(kind,status,matches=[],checkable){
          const at=matches.reduce((latest,n)=>Math.max(latest,n.at),0);
          const path=outline?grouping.path(group,folder):agentTitle(group);
          rows[kind].push({key,name:item.name,icon:item.icon,path,status:status||elapsed(at),
            result:matches[0]?.id,at,checkable});
          kinds.push(kind);
        }
        if(!lost&&busy.has(key)){
          add("active",item.waiting?(item.busy?"处理中 · ":"")+"排队 "+item.waiting:"处理中");
        }
        const fresh=notes.filter(n=>!n.failed),failed=notes.filter(n=>n.failed);
        if(fresh.length)add("unread","",fresh);
        const issue=uncertain?"发送待确认":lost&&busy.has(key)?"断线前处理中":failed.length?"任务未完成":"";
        if(issue){
          const checkable=uncertain&&id===key&&view?.binding&&!posting&&!direct?.active()&&
            !room.matches(".viewing-host,.viewing-file")?pending.request:null;
          add("attention",issue,failed,checkable);
        }
        if(!kinds.length)continue;
        flags.set(key,kinds);
        // Folded branches summarize all descendants, including nested projects.
        for(let parent=folder;parent!=null;parent=parent?folders.get(parent)||"":null){
          const index=owner+":"+parent;
          if(!branches.has(index))branches.set(index,new Set());
          for(const kind of kinds)branches.get(index).add(kind);
        }
      }
    }
    for(const kind of ["unread","attention"])rows[kind].sort((a,b)=>b.at-a.at);
    // Closed panels only need counts. Avoid serializing uploaded icons then.
    const counts=Object.values(rows).map(entries=>entries.length);
    const next=JSON.stringify(panel.hidden?counts:[rows,unavailable,offline]);
    if(stamp!==next){
      stamp=next;
      bar.classList.toggle("wide-count",counts.some(n=>n>=10));
      const summary=["会话概览"];
      for(const [kind,counter] of Object.entries(counters)){
        const n=rows[kind].length;
        counter.lastElementChild.textContent=n>99?"99+":String(n);
        counter.classList.toggle("has-items",n>0);
        summary.push(titles[kind]+" "+n);
      }
      bar.dataset.tip=summary.join("，");
      bar.setAttribute("aria-label",bar.dataset.tip);
      if(!panel.hidden)renderPanel();
    }
    return Array.from(flags);
  }
  function mark(button,kinds){
    if(!kinds)return;
    const marks=label("span","","overview-marks");
    const labels=[];
    for(const kind of Object.keys(titles)){
      if(!kinds.has(kind))continue;
      marks.append(glyph(kind,true));labels.push(titles[kind]);
    }
    marks.dataset.tip=labels.join(" · ");
    marks.setAttribute("aria-hidden","true");
    const description=button.getAttribute("aria-description");
    button.setAttribute("aria-description",[description,marks.dataset.tip].filter(Boolean).join("，"));
    button.append(marks);
  }
  // Keep the previous confirmed activity while a host is offline, even if
  // the disconnected directory reports an empty queue. Drop archived rows.
  function directory(){
    const next=new Set();
    for(const group of groups)for(const item of group.sessions){
      if((!item.paused&&working(item))||((!group.ready||item.online===false)&&busy.has(item.id)))next.add(item.id);
    }
    busy=next;offline=false;
    refresh();
  }
  function clearSendWarning(){
    if(issue===uncertainSend||issue===missingSend){issue="";controls()}
  }
  async function refresh(){
    if(polling||document.hidden)return;
    polling=true;
    const pending=Array.from(unconfirmed).filter(([,p])=>!p.confirmed&&!p.checked);
    const check=pending.slice(offset).concat(pending.slice(0,offset)).slice(0,8).map(([key,p])=>[key,p.request]);
    offset=pending.length?(offset+check.length)%pending.length:0;
    const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),8000);
    try{
      const response=await fetch("/",{method:"POST",credentials:"same-origin",cache:"no-store",
        signal:controller.signal,headers:{"Content-Type":"application/json","X-Rewire":"web-account"},
        body:JSON.stringify({op:"overview",account:readAccount,seen:[],check})});
      if(response.status===401)window.dispatchEvent(new Event("rewire-sign-in"));
      if(!response.ok)throw Error();
      const data=await response.json();
      if(!data.unread||!Array.isArray(data.confirmed))throw Error();
      unread=data.unread;unavailable=false;
      for(const [key,p] of unconfirmed){
        if(!data.confirmed.includes(p.request))continue;
        p.confirmed=true;
        if(key===id&&!posting)clearSendWarning();
      }
    }catch{unavailable=true}
    finally{clearTimeout(timer);polling=false}
    drawPicker();
  }
  // The button can be clicked before the first directory response.
  update();
  return {update,directory,offline:()=>{offline=true},close,opened:()=>!panel.hidden,reveal,cancelJump:()=>{jump=null},
    decorate:(button,key)=>{if(flags.has(key))mark(button,new Set(flags.get(key)))},
    branch:(button,owner,folder)=>mark(button,branches.get(owner+":"+folder))};
}
