// The relay delivers individual events. Pair only matching steps in one
// execution, in start order, without changing the event cursors.
function journalSteps(events){
  const steps=[],active=new Map();
  for(const r of events){
    const step=r.details?.step;
    if(r.kind==="gap"||r.kind==="paused"||r.kind==="end")active.clear();
    const key=r.run&&step>0&&Number.isSafeInteger(step)&&Object.hasOwn(activityGlyph,r.kind)
      ?JSON.stringify([r.run,r.kind,step]):null;
    const first=key&&active.get(key);
    if(first&&r.status!=="running"){
      first.end=r;
      active.delete(key);
    }else{
      const item={start:r,end:r};
      if(key&&r.status==="running")active.set(key,item);
      steps.push(item);
    }
  }
  return steps;
}
function journalTitle(r){
  let text=r.text;
  const ms=r.details?.durationMs;
  // Strip only the relay's exact suffix. The source event remains available.
  if(Number.isSafeInteger(ms)&&text.endsWith(" · "+ms+" ms"))text=text.slice(0,-(" · "+ms+" ms").length);
  const state={running:"开始",done:"完成",failed:"失败",stopped:"中断"}[r.status];
  if((r.details?.step>0||r.kind==="end")&&r.kind!=="note"&&state&&text.endsWith(" · "+state))
    text=text.slice(0,-(" · "+state).length);
  return text||r.text;
}
function journalDuration(ms){
  if(!Number.isSafeInteger(ms)||ms<0)return "";
  if(ms<1000)return ms+" ms";
  if(ms<60000)return Math.round(ms/100)/10+" 秒";
  return Math.floor(ms/60000)+" 分 "+Math.floor(ms/1000)%60+" 秒";
}
function timelineFragment(records,old,moreRecent){
  const fragment=document.createDocumentFragment();
  const time=new Intl.DateTimeFormat("zh-CN",{hour:"2-digit",minute:"2-digit",second:"2-digit",hour12:false});
  const date=new Intl.DateTimeFormat("zh-CN",{year:"numeric",month:"2-digit",day:"2-digit"});
  const glyph={...activityGlyph,request:"chat",lease:"executor",started:"play",result:"check",end:"stop",
    paused:"pause",gap:"warn",transport:"pulse",rowboat:"chat",final:"chat"};
  const tail=records.at(-1);
  // Keep disclosures open across page boundaries. In a long run a page
  // can change both ends of a group, leaving only its inner steps in common.
  const previous=new Map();
  for(const d of old.querySelectorAll("details")){
    previous.set(d.dataset.key,d.open);
    previous.set(d.dataset.edge,d.open);
    if(d.classList.contains("trace-step")){
      const section=d.closest(".trace-call"),group=d.closest(".trace-batch");
      for(const key of [d.dataset.key,d.dataset.edge]){
        const seq=key.slice("step".length);
        if(section)previous.set("call"+seq,section.open);
        if(group)previous.set("batch"+seq,group.open);
      }
    }
  }
  function fold(kind,first,last,expanded=false){
    const d=document.createElement("details"),summary=document.createElement("summary");
    d.className="trace-"+kind;
    d.dataset.key=kind+first;
    d.dataset.edge=kind+last;
    d.open=previous.get(d.dataset.key)??previous.get(d.dataset.edge)??expanded;
    summary.dataset.pin=d.dataset.key;
    summary.dataset.edge=d.dataset.edge;
    d.append(summary);
    return d;
  }
  function stamp(r){
    const t=label("time",time.format(r.at));
    t.title=date.format(r.at)+" "+t.textContent+" · #"+r.seq;
    t.dateTime=new Date(r.at).toISOString();
    return t;
  }
  function raw(r){
    const item=label("div","","trace-raw");
    item.dataset.pin="raw"+r.seq;
    item.append(label("span","#"+r.seq,"trace-index"),stamp(r),label("span",r.text,"trace-original"));
    return item;
  }
  function operation({start,end}){
    const d=fold("step",start.seq,end.seq),line=d.firstElementChild;
    const failed=end.status==="failed"||end.kind==="gap",stopped=end.status==="stopped";
    const running=end.status==="running"&&end.details?.step>0;
    const live=running&&!moreRecent&&tail.run===end.run&&!["gap","end","paused"].includes(tail.kind);
    const name=journalTitle(end);
    line.dataset.seq=start.seq;
    line.dataset.kind=end.kind;
    line.dataset.state=failed?"failed":stopped?"stopped":live?"running":"done";
    line.append(actionIcon(glyph[end.kind]||"info","trace-icon"),label("span",name,"trace-name"));
    if(failed||stopped||running){
      const state=failed?(end.kind==="gap"?"缺失":"失败"):stopped?"已停止":live?"进行中":"开始";
      const badge=label("span","","trace-state");
      if(live||failed)badge.append(actionIcon(live?"spinner":"warn",live?"spinner":""));
      badge.append(state);
      line.append(badge);
    }
    const duration=journalDuration(end.details?.durationMs);
    if(duration)line.append(label("span",duration,"trace-duration"));
    line.append(stamp(start));
    line.title=name+" · #"+start.seq+(end===start?"":" → #"+end.seq);
    const log=label("div","","trace-log");
    if(end.details?.step>0)log.append(label("div","步骤 "+end.details.step,"trace-meta"));
    log.append(raw(start));
    if(end!==start)log.append(raw(end));
    d.append(log);
    return d;
  }
  function batch(steps){
    const first=steps[0].start,last=steps.at(-1).start;
    const expanded=steps.some(s=>previous.get("step"+s.start.seq)||previous.get("step"+s.end.seq));
    const d=fold("batch",first.seq,last.seq,expanded),line=d.firstElementChild;
    const title=journalTitle(steps[0].end);
    const same=steps.every(s=>journalTitle(s.end)===title);
    line.dataset.kind=first.kind;
    line.append(actionIcon(activityGlyph[first.kind],"trace-icon"),
      label("span",same?title:activityGroup[first.kind],"trace-name"),
      label("span",steps.length+" 次","trace-total"),actionIcon("chevron-right","trace-arrow"));
    if(steps.every(s=>Number.isSafeInteger(s.end.details?.durationMs))){
      const ms=steps.reduce((total,s)=>total+s.end.details.durationMs,0);
      const duration=label("span",journalDuration(ms),"trace-duration");
      duration.title="各步骤合计耗时";
      line.append(duration);
    }
    line.append(stamp(first));
    const body=label("div","","trace-children");
    for(const step of steps)body.append(operation(step));
    d.append(body);
    return d;
  }
  for(let i=0;i<records.length;){
    const start=i,first=records[i++];
    while(i<records.length&&records[i].call===first.call)i++;
    const steps=journalSteps(records.slice(start,i));
    let parent=fragment;
    if(first.call){
      const section=fold("call",first.seq,records[i-1].seq,true);
      const header=section.firstElementChild;
      const code=label("code",first.call);
      code.title=first.call;
      header.append(actionIcon("chevron-right","trace-arrow"),label("span","调用"),code,label("time",date.format(first.at)));
      fragment.append(section);
      parent=section;
    }
    for(let j=0;j<steps.length;){
      const start=j,step=steps[j++],r=step.end;
      if(r.status==="done"&&Object.hasOwn(activityGroup,r.kind)&&!r.text.startsWith("延迟补传 · ")){
        while(j<steps.length&&steps[j].end.status==="done"&&steps[j].end.run===r.run&&
              steps[j].end.kind===r.kind&&!steps[j].end.text.startsWith("延迟补传 · "))j++;
      }
      parent.append(j-start===1?operation(step):batch(steps.slice(start,j)));
    }
  }
  return fragment;
}

// The stable session id owns the cursor. A lease, executor or context change
// starts a new group in the same log without discarding previous groups.
function createJournal(){
  const dialog=el("journal-dialog"),rows=el("journal-rows"),status=el("journal-status");
  const latest=el("journal-latest");
  const buttons=[el("show-journal"),el("phone-journal")];
  const tabs=el("journal-views"),pane=el("journal-pane"),heading=el("queue-title");
  const all=el("journal-all"),messages=el("journal-activity"),calls=el("journal-queue");
  const shortcut=el("show-journal"),handle=el("hide-calls"),badge=el("call-count");
  let docked=false,selected=messages,session="";
  const kinds=new Set(["request","resume","note","final","paused","context","gap","result","lease"]);
  let activity=false,hasEarlier=false,hasLater=false,previousTop=0,ready=false;
  const clock=new Intl.DateTimeFormat("zh-CN",{month:"2-digit",day:"2-digit",hour:"2-digit",
    minute:"2-digit",second:"2-digit",hour12:false});
  let owner="",generation=0,timer,request,records=[],following=true,loading=false;
  function stop(){
    generation++;
    clearTimeout(timer);
    request?.abort();
    request=null;
    loading=false;
  }
  function close(){
    stop();
    owner="";
    records=[];
    rows.replaceChildren();
    ready=false;latest.hidden=true;hint("");
    if(dialog.open)dialog.close();
  }
  // The desktop drawer and phone dialog share a single scrolling reader.
  // A read-only device keeps the original queue alone.
  function dock(enabled){
    close();
    docked=enabled;
    selected=messages;
    queue.classList.toggle("with-history",docked);
    heading.hidden=docked;
    calls.hidden=!docked;
    queueRows.hidden=false;
    pane.hidden=false;
    queue.setAttribute("aria-label",docked?"会话详情":"当前调用与等待队列");
    handle.dataset.tip=docked?"收起会话详情":"收起调用队列";
    handle.setAttribute("aria-label",handle.dataset.tip);
    if(docked){
      tabs.prepend(messages);
      calls.append(badge);
      queueRows.before(tabs,pane);
      queueRows.setAttribute("role","tabpanel");
      queueRows.setAttribute("aria-labelledby",calls.id);
      shortcut.removeAttribute("aria-haspopup");
      shortcut.setAttribute("aria-controls",queue.id);
    }else{
      heading.append(badge);
      tabs.prepend(all);
      dialog.append(tabs,pane);
      queueRows.removeAttribute("role");
      queueRows.removeAttribute("aria-labelledby");
      shortcut.setAttribute("aria-haspopup","dialog");
      shortcut.setAttribute("aria-controls",dialog.id);
    }
    expandQueue(!queue.hidden);
  }
  function update(){
    const enabled=!!(canWrite&&id&&view?.id===id);
    buttons.forEach(b=>b.hidden=!enabled);
    if(owner&&(!enabled||owner!==id))close();
    if(session!==id){session=id;selected=messages}
    const inline=!!(enabled&&!handset&&view.control&&!isArchived());
    if(inline!==docked)dock(inline);
  }
  function drawer(open,tab){
    if(open)select(tab||selected);
    else close();
  }
  const pageSize=60,limit=8*pageSize;
  const gap=()=>Math.max(0,rows.scrollHeight-rows.clientHeight-rows.scrollTop);
  const atBottom=()=>gap()<=2;
  const visible=()=>!!(owner&&owner===id&&view?.id===id&&canWrite&&
    (docked?!queue.hidden&&!pane.hidden:dialog.open));
  function hint(text){
    status.hidden=!text;
    if(status.textContent!==text)status.textContent=text;
    status.classList.toggle("empty",!records.length);
  }
  function refreshJump(){
    latest.hidden=!records.length||following||(!hasLater&&gap()<Math.max(72,rows.clientHeight*.8));
  }
  function bottom(){
    rows.scrollTop=rows.scrollHeight;
    previousTop=rows.scrollTop;
  }
  function messagesFragment(data){
    const fragment=document.createDocumentFragment();
    for(const r of data){
      const item=label("div","","journal-message"),stamp=label("time",clock.format(r.at));
      item.dataset.seq=String(r.seq);
      item.dataset.pin="message"+r.seq;
      item.dataset.kind=r.kind;
      item.dataset.state=r.kind==="gap"?"gap":r.status;
      stamp.title="序号 "+r.seq;
      item.append(label("span",r.kind==="request"?"收到请求 "+r.call:r.text),stamp);
      fragment.append(item);
    }
    return fragment;
  }
  // Use a visible row rather than the scroll height delta. A page can
  // finish an existing step, extend a group, or evict rows at the far end.
  function anchor(){
    const box=rows.getBoundingClientRect(),keep=[];
    for(const el of rows.querySelectorAll("[data-pin]")){
      const rect=el.getBoundingClientRect();
      if(!rect.height||rect.bottom<=box.top)continue;
      if(rect.top>=box.bottom)break;
      keep.push({key:el.dataset.pin,edge:el.dataset.edge,offset:rect.top-box.top});
    }
    // A call header or batch can move to the start of an earlier page.
    // Prefer a visible event within it over the header itself.
    return keep.sort((a,b)=>Number(/^(call|batch)/.test(a.key))-Number(/^(call|batch)/.test(b.key)));
  }
  function restore(keep,fallback){
    const y=rows.getBoundingClientRect().top;
    const nodes=new Map();
    for(const el of rows.querySelectorAll("[data-pin]")){
      nodes.set(el.dataset.pin,el);
      if(el.dataset.edge)nodes.set(el.dataset.edge,el);
    }
    for(const {key,edge,offset} of keep){
      const el=nodes.get(key)||nodes.get(edge);
      if(el&&el.getClientRects().length){
        rows.scrollTop+=el.getBoundingClientRect().top-y-offset;
        return;
      }
    }
    rows.scrollTop=fallback;
  }
  function render(page,mode){
    const older=mode==="older",fresh=mode==="latest",list=page.rows;
    let next=records,earlier=hasEarlier,later=hasLater;
    if(fresh||older){
      next=older?list.concat(records):list;
      earlier=activity?page.more:next[0]?.seq>1;
      later=!fresh&&(hasLater||next.length>limit);
      next=next.slice(0,limit);
    }else{
      next=records.concat(list);
      if(next.length>limit){earlier=true;next=next.slice(-limit)}
      later=activity?page.more:list.length===pageSize;
    }
    if(fresh||list.length||later!==hasLater){
      const pin=fresh||following,top=rows.scrollTop,height=rows.scrollHeight;
      const keep=pin?null:anchor();
      const focus=rows.contains(document.activeElement)?document.activeElement.dataset.pin:null;
      const content=activity?messagesFragment(next):timelineFragment(next,rows,later);
      rows.replaceChildren(content);
      if(focus)rows.querySelector('[data-pin="'+focus+'"]')?.focus({preventScroll:true});
      if(pin)bottom();
      else restore(keep,top+(older?rows.scrollHeight-height:0));
      previousTop=rows.scrollTop;
    }
    records=next;hasEarlier=earlier;hasLater=later;ready=true;
    if(!following&&atBottom()&&!hasLater)following=true;
    hint(page.pending?"等待节点补传":records.length?"":activity?"还没有活动消息":"暂无记录");
    refreshJump();
  }
  function validate(page,after,before){
    if(!page?.ok||page.id!==owner||!Array.isArray(page.rows)||page.rows.length>pageSize)throw Error();
    if(activity?page.projection!=="activity"||typeof page.more!=="boolean":page.projection!=null)throw Error();
    let tail=after;
    for(const r of page.rows){
      if(!Number.isSafeInteger(r.seq)||r.seq<=tail||before&&r.seq>=before||
        !Number.isFinite(r.at)||Math.abs(r.at)>8640000000000000||typeof r.text!=="string")throw Error();
      if(activity?!kinds.has(r.kind):tail&&r.seq!==tail+1)throw Error();
      tail=r.seq;
    }
    if(!page.rows.length&&(before||page.more)||before&&!activity&&tail+1!==before)throw Error();
  }
  async function load(mode){
    if(!visible()||loading)return;
    const seq=++generation;
    clearTimeout(timer);
    const after=mode==="follow"||mode==="later"?records.at(-1)?.seq||0:0;
    const before=mode==="older"?records[0]?.seq||0:0;
    const ac=request=new AbortController(),timeout=setTimeout(()=>ac.abort(),5000);
    loading=mode;
    let retry=false;
    try{
      const response=await sessionFetch({cache:"no-store",method:"POST",signal:ac.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1","X-Rewire-Session":owner,
          "Content-Type":"application/json"},body:JSON.stringify({op:"web-journal",after,before,
            ...(activity?{projection:"activity"}:{}),...(mode==="follow"&&!after?{follow:true}:{})})});
      if(seq!==generation||!visible())return;
      if(response.status===403){deny();return}
      const page=await response.json();
      if(seq!==generation||!visible())return;
      if(page?.reason==="restricted"){deny();return}
      if(!response.ok)throw Error();
      validate(page,after,before);
      // A scroll can race the network callback before its scroll event runs.
      if(mode==="follow"&&!atBottom()){following=false;refreshJump();return}
      render(page,mode);
    }catch{
      if(seq===generation){
        retry=true;
        hint("连接中断，正在重试…");
      }
    }finally{
      clearTimeout(timeout);
      if(seq===generation){
        loading=false;request=null;
        if(retry)timer=setTimeout(()=>load(mode),1400);
        else if(following){
          // A compact group can occupy one line for a whole page of tools.
          if(hasEarlier&&!hasLater&&records.length<limit&&rows.scrollHeight<=rows.clientHeight+2)
            timer=setTimeout(()=>load("older"),0);
          else timer=setTimeout(()=>load("follow"),hasLater?0:750);
        }
      }
    }
  }
  function resume(){
    if(!visible()||!ready)return;
    stop();
    following=true;
    bottom();
    refreshJump();
    load("follow");
  }
  function track(){
    if(!visible()||!ready)return;
    const y=rows.scrollTop,up=y<previousTop;
    previousTop=y;
    if(atBottom()){
      if(!following)resume();
      return;
    }
    if(following){stop();following=false}
    refreshJump();
    const near=Math.min(96,rows.clientHeight*.35);
    if(up&&y<=near&&hasEarlier){
      if(loading==="later")stop();
      load("older");
    }else if(!up&&gap()<=near&&hasLater){
      if(loading==="older")stop();
      load("later");
    }
  }
  rows.addEventListener("scroll",track,{passive:true});
  // A collapsed page can fit in the viewport and have no native scroll range.
  function edge(direction){
    if(!visible()||!ready)return;
    if(direction>0&&atBottom()&&!following){resume();return}
    if(rows.scrollTop>1||direction>=0||!hasEarlier||loading==="older")return;
    stop();following=false;
    load("older");
  }
  rows.addEventListener("wheel",e=>edge(e.deltaY),{passive:true});
  let touch;
  rows.addEventListener("touchstart",e=>{touch=e.touches[0]?.clientY},{passive:true});
  rows.addEventListener("touchmove",e=>{
    const delta=touch-e.touches[0]?.clientY;
    if(touch!=null&&Math.abs(delta)>10){edge(delta);touch=null}
  },{passive:true});
  rows.addEventListener("keydown",e=>{
    if(["Home","PageUp","ArrowUp"].includes(e.key))edge(-1);
    if(["End","PageDown","ArrowDown"].includes(e.key))edge(1);
  });
  rows.addEventListener("click",e=>{
    const summary=e.target.closest("summary");
    if(!summary)return;
    requestAnimationFrame(()=>{
      if(!visible()||!rows.contains(summary))return;
      const box=rows.getBoundingClientRect(),d=summary.parentElement;
      if(d.open){
        const dy=Math.min(d.getBoundingClientRect().bottom-box.bottom,summary.getBoundingClientRect().top-box.top);
        if(dy>0)rows.scrollTop+=dy;
      }
      track();
    });
  });
  if(typeof ResizeObserver!=="undefined"){
    new ResizeObserver(()=>{
      if(!visible()||!ready||!rows.clientHeight)return;
      if(following)bottom();
      else track();
    }).observe(rows);
  }
  latest.addEventListener("click",()=>{
    if(!visible())return;
    rows.focus({preventScroll:true});
    if(!hasLater){resume();return}
    stop();following=true;
    refreshJump();
    load("latest");
  });
  function deny(){
    if(docked)expandQueue(false);
    else close();
  }
  function select(tab){
    if(tab.hidden||!canWrite||!id||view?.id!==id)return;
    if(tab===selected&&owner===id)return;
    selected=tab;
    for(const button of tabs.children){
      button.setAttribute("aria-selected",String(button===tab));
      button.tabIndex=button===tab?0:-1;
    }
    if(docked)queueRows.hidden=tab!==calls;
    pane.hidden=tab===calls;
    if(tab===calls){
      close();
      drawQueue();
      return;
    }
    stop();
    owner=id;
    activity=tab===messages;
    pane.setAttribute("aria-labelledby",tab.id);
    rows.setAttribute("aria-label",activity?"活动消息":"时间线记录");
    records=[];following=true;hasEarlier=false;hasLater=false;
    ready=false;previousTop=0;latest.hidden=true;
    rows.replaceChildren();
    hint("正在读取…");
    load("latest");
  }
  function open(){
    if(!canWrite||!id||view?.id!==id)return;
    if(docked){
      expandQueue(true,all);
      all.focus({preventScroll:true});
      return;
    }
    el("journal-session").textContent=title.textContent;
    dialog.showModal();
    select(all);
  }
  for(const tab of tabs.children)tab.addEventListener("click",()=>select(tab));
  tabs.addEventListener("keydown",event=>{
    const visible=Array.from(tabs.children).filter(b=>!b.hidden);
    const index=visible.indexOf(event.target),n=visible.length;
    if(index<0)return;
    const next={ArrowLeft:(index+n-1)%n,ArrowRight:(index+1)%n,Home:0,End:n-1}[event.key];
    if(next===undefined)return;
    event.preventDefault();
    select(visible[next]);
    visible[next].focus({preventScroll:true});
  });
  for(const button of buttons)button.addEventListener("click",open);
  el("journal-close").addEventListener("click",close);
  dialog.addEventListener("close",()=>{if(!docked&&!dialog.open)close()});
  onBackdrop(dialog,close);
  return {update,drawer};
}
