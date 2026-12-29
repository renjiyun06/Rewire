// Members use the same conversation pane without loading the node UI.
// Keep requests, drafts and selection independent of the agent session poller.
window.mountRewireChats=function(workspace){
  const el=id=>document.getElementById(id),me=document.body.dataset.webUser;
  const make=(tag,cls,text)=>{
    const node=document.createElement(tag);
    if(cls)node.className=cls;
    if(text!=null)node.textContent=text;
    return node;
  };
  const fragment=el("dm-template").content.cloneNode(true);
  const section=fragment.querySelector("#dm-section"),pane=fragment.querySelector("#dm-pane");
  const dialog=fragment.querySelector("#dm-dialog");
  const root=workspace?el("session"):make("main","dm-member");
  const touch=!!navigator.userAgentData?.mobile||/Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent)||
    (navigator.platform==="MacIntel"&&navigator.maxTouchPoints>1);
  const phone=workspace?.handset??(touch&&Math.min(innerWidth,screen.width||innerWidth,screen.height||innerHeight)<740);
  if(phone)document.documentElement.classList.add("dm-phone");
  let rail;
  if(workspace){
    el("archive-back").before(section);
    root.querySelector(".room-grid").append(pane);
  }else{
    // Use the existing brand and account controls, without any owner markup.
    el("login-layout").remove();
    document.body.classList.add("dm-page");
    rail=make("aside","dm-rail");
    const brand=make("div","dm-brand"),foot=make("div","dm-foot");
    const mark=document.querySelector(".beacon img");
    if(mark)brand.append(mark);
    brand.append(document.querySelector("header .wordmark"));
    const logout=document.querySelector("#web-empty [data-web-logout]");
    logout.className="";
    foot.append(el("web-identity"),logout);
    rail.append(brand,section,foot);
    root.append(rail,pane);
    document.querySelector("main").replaceWith(root);
    document.title="Rewire · 聊天";
    pane.hidden=false;el("dm-back").hidden=false;
  }
  document.body.append(dialog);
  const fold=el("dm-fold"),add=el("dm-new"),list=el("dm-list"),state=el("dm-state");
  const feed=el("dm-feed"),messages=el("dm-messages"),older=el("dm-older");
  const title=el("dm-title"),other=el("dm-with"),welcome=el("dm-welcome"),start=el("dm-start");
  const compose=el("dm-compose"),field=el("dm-text"),send=el("dm-send"),latest=el("dm-latest");
  const form=el("dm-form"),peer=el("dm-peer"),subject=el("dm-subject"),create=el("dm-create");
  if(phone){
    el("dm-back").hidden=false;
    field.setAttribute("enterkeyhint","enter");
    send.title="发送";
    send.addEventListener("mousedown",e=>{if(document.activeElement===field)e.preventDefault()});
    if(workspace){
      section.hidden=true;
      add.append("发起聊天");
    }
  }
  const drafts=new Map(),pending=new Map();
  const choiceKey="rewire.tab.chat.v1",foldKey="rewire.chatsFolded.v1";
  let threads=[],contacts=[],current="",revision="",choice="",generation=0;
  let writable=false,loaded=false,first=0,last=0,reading=0;
  let syncing=false,dirty=false,timer;
  try{choice=sessionStorage.getItem(choiceKey)||""}catch{}
  const selected=()=>threads.find(t=>t.id===current);
  const active=()=>!!current;
  const caption=t=>t.subject||t.peer;
  const name=t=>t.subject?t.subject+" · "+t.peer:t.peer;
  function hint(node,text=""){
    node.hidden=!text;node.textContent=text;
  }
  async function request(op,fields={}){
    const response=await fetch("/",{
      method:"POST",credentials:"same-origin",cache:"no-store",redirect:"error",
      headers:{"Content-Type":"application/json","X-Rewire":"web-chats"},
      body:JSON.stringify({op,account:me,...fields}),signal:AbortSignal.timeout(12000)
    });
    if(response.status===401){
      window.dispatchEvent(new Event("rewire-sign-in"));
      throw Error("登录已失效");
    }
    if(!response.ok){
      const error=Error();
      error.explanation=({400:"请检查填写的内容。",403:"当前设备只有查看权限。",404:"该聊天已不可用。",
        409:"内容已发生变化，请重新确认。"})[response.status];
      throw error;
    }
    return response.status===204?null:response.json();
  }
  function folded(value){
    list.hidden=value;
    el("dm-total").hidden=!value||!el("dm-total").textContent;
    fold.setAttribute("aria-expanded",String(!value));
    fold.setAttribute("aria-label",value?"展开聊天":"收起聊天");
    try{localStorage.setItem(foldKey,value?"1":"0")}catch{}
  }
  if(workspace)try{folded(localStorage.getItem(foldKey)==="1")}catch{}
  fold.addEventListener("click",()=>folded(!list.hidden));
  function draw(){
    const focus=document.activeElement?.dataset?.chat;
    const total=threads.reduce((sum,t)=>sum+t.unread,0);
    hint(el("dm-total"),total?String(total):"");
    if(!list.hidden)el("dm-total").hidden=true;
    if(workspace){
      el("picker-open").classList.toggle("dm-unread",!!total);
      workspace.unread(total);
    }
    const rows=document.createDocumentFragment();
    for(const t of threads){
      const row=make("button","dm-item");
      row.type="button";row.dataset.chat=t.id;
      const draft=!!drafts.get(t.id)?.text.trim()&&current!==t.id;
      row.title=name(t);
      row.setAttribute("aria-label",name(t)+(draft?"，有草稿":"")+(t.unread?"，"+t.unread+" 条未读":""));
      if(current===t.id)row.setAttribute("aria-current","true");
      row.append(make("span","dm-person",t.peer.slice(0,1).toUpperCase()),make("span","dm-name",caption(t)));
      if(t.subject)row.append(make("small","dm-peer",t.peer));
      if(draft)row.append(make("small","dm-draft","草稿"));
      if(t.unread)row.append(make("span","dm-count",String(t.unread)));
      row.addEventListener("click",()=>open(t));
      rows.append(row);
    }
    if(!threads.length&&loaded&&writable&&contacts.length){
      const button=make("button","dm-item dm-first",contacts.length===1?"和 "+contacts[0]+" 聊天":"发起聊天");
      button.type="button";button.addEventListener("click",newChat);
      rows.append(button);
    }
    list.replaceChildren(rows);
    if(focus)Array.from(list.children).find(b=>b.dataset.chat===focus)?.focus({preventScroll:true});
    add.disabled=!writable||!contacts.length;
    add.title=!writable?"当前设备仅可查看":!contacts.length?"暂无其他用户":"发起聊天";
    if(!current&&!workspace){
      welcome.hidden=false;feed.hidden=true;
      welcome.querySelector("h2").textContent=!loaded?"正在读取聊天…":!contacts.length?"暂无其他用户":
        threads.length?"从左侧选择聊天":"开始聊天";
      start.hidden=add.disabled;
      start.textContent=contacts.length===1?"和 "+contacts[0]+" 聊天":"发起聊天";
    }
  }
  // Keep focus on the combobox. Navigation previews a row, only a deliberate
  // selection changes the recipient. Escape first closes the list, then the dialog.
  const choices=el("dm-contacts"),option=el("dm-contact").content.firstElementChild;
  let highlighted=null,prefix="",typedAt=0;
  function closePeers(){
    choices.hidden=true;
    peer.setAttribute("aria-expanded","false");
    peer.removeAttribute("aria-activedescendant");
    highlighted=null;prefix="";
  }
  function selectPeer(name){
    closePeers();
    peer.value=name;
    peer.querySelector("span").textContent=name||"选择用户";
    peer.title=name;
    create.disabled=!name;
  }
  function highlight(row){
    if(!row)return;
    highlighted?.removeAttribute("data-active");
    highlighted=row;
    row.dataset.active="";
    peer.setAttribute("aria-activedescendant",row.id);
    row.scrollIntoView({block:"nearest"});
  }
  function placePeers(){
    if(choices.hidden)return;
    const r=peer.getBoundingClientRect(),gap=4;
    const viewport=phone&&window.visualViewport;
    const top=viewport?.offsetTop||0,bottom=top+(viewport?.height||innerHeight);
    const below=bottom-r.bottom-gap-8,above=r.top-top-gap-8;
    choices.style.left=r.left+"px";
    choices.style.width=r.width+"px";
    const up=above>below&&below<Math.min(choices.scrollHeight+2,innerHeight*.42,300);
    choices.style.setProperty("--available",Math.max(0,up?above:below)+"px");
    choices.style.top=up?"auto":r.bottom+gap+"px";
    choices.style.bottom=up?innerHeight-r.top+gap+"px":"auto";
  }
  function openPeers(){
    if(peer.disabled||!choices.hidden||!contacts.length)return;
    choices.replaceChildren(...contacts.map((name,index)=>{
      const row=option.cloneNode(true);
      row.id="dm-peer-"+index;
      row.dataset.name=name;
      row.firstElementChild.textContent=name;
      row.setAttribute("aria-selected",String(name===peer.value));
      row.addEventListener("click",()=>{selectPeer(name);peer.focus()});
      return row;
    }));
    peer.focus({preventScroll:true});
    peer.setAttribute("aria-expanded","true");
    choices.hidden=false;choices.scrollTop=0;
    placePeers();
    highlight(choices.querySelector("[aria-selected=true]"));
  }
  peer.addEventListener("click",()=>choices.hidden?openPeers():closePeers());
  peer.addEventListener("keydown",event=>{
    const key=event.key,open=!choices.hidden;
    if(event.isComposing||event.ctrlKey||event.metaKey)return;
    if(key==="Tab"){closePeers();return}
    if(key==="Escape"&&!open)return;
    if(key==="Escape")closePeers();
    else if(key==="Enter"||key===" "){
      if(!open)openPeers();
      else if(highlighted)selectPeer(highlighted.dataset.name);
      else closePeers();
    }else if(["ArrowDown","ArrowUp","Home","End"].includes(key)){
      openPeers();
      const first=choices.firstElementChild,last=choices.lastElementChild;
      if(key==="Home")highlight(first);
      else if(key==="End")highlight(last);
      else if(!highlighted)highlight(key==="ArrowDown"?first:last);
      else if(open)highlight(key==="ArrowDown"?highlighted.nextElementSibling:highlighted.previousElementSibling);
    }else if(key.length===1&&!event.altKey){
      openPeers();
      const now=performance.now();
      prefix=(now-typedAt<700?prefix:"")+key.toLowerCase();typedAt=now;
      highlight(Array.from(choices.children).find(row=>row.dataset.name.toLowerCase().startsWith(prefix)));
    }else return;
    event.preventDefault();event.stopPropagation();
  });
  choices.addEventListener("mousedown",event=>event.preventDefault());
  function dismissPeers(event){
    if(!choices.hidden&&!choices.contains(event.target)&&!peer.contains(event.target))closePeers();
  }
  dialog.addEventListener("pointerdown",dismissPeers);
  dialog.addEventListener("focusin",dismissPeers);
  dialog.addEventListener("scroll",placePeers);
  dialog.addEventListener("close",closePeers);
  window.addEventListener("resize",()=>{
    placePeers();
    highlighted?.scrollIntoView({block:"nearest"});
  });
  function newChat(){
    if(add.disabled||dialog.open)return;
    selectPeer(contacts.length===1?contacts[0]:"");
    subject.value="";hint(el("dm-error"));
    dialog.showModal();
    (contacts.length===1?subject:peer).focus();
  }
  let creating;
  add.addEventListener("click",newChat);
  start.addEventListener("click",newChat);
  el("dm-cancel").addEventListener("click",()=>dialog.close());
  dialog.addEventListener("cancel",event=>{
    if(peer.disabled||!choices.hidden){event.preventDefault();closePeers()}
  });
  form.addEventListener("submit",async event=>{
    event.preventDefault();
    if(create.disabled||!peer.value)return;
    if(creating?.peer!==peer.value||creating?.subject!==subject.value.trim()){
      creating={peer:peer.value,subject:subject.value.trim(),request:crypto.randomUUID()};
    }
    const controls=[create,el("dm-cancel"),peer,subject];
    for(const b of controls)b.disabled=true;
    hint(el("dm-error"));
    try{
      const result=await request("create",creating);
      creating=null;dialog.close();folded(false);
      choice=result.id;revision="";sync();
    }catch(error){
      hint(el("dm-error"),error.explanation||"创建结果未确认，请重试。");
    }finally{for(const b of controls)b.disabled=false}
  });
  function saveDraft(){
    if(!current)return;
    const text=field.value;
    if(text)drafts.set(current,{text,begin:field.selectionStart,end:field.selectionEnd});
    else drafts.delete(current);
  }
  function setCurrent(id){
    saveDraft();
    current=id;choice="";generation++;first=last=reading=0;
    messages.replaceChildren();older.hidden=true;latest.hidden=true;
    root.classList.toggle("dm-current",!!id);
    try{
      if(id)sessionStorage.setItem(choiceKey,id);
      else sessionStorage.removeItem(choiceKey);
    }catch{}
    pane.hidden=!!workspace&&!current;
    draw();
  }
  function open(thread,focus=true){
    const change=current!==thread.id;
    if(!current)workspace?.beforeEnter();
    if(change)setCurrent(thread.id);
    workspace?.enter();
    title.textContent=caption(thread);
    other.textContent=thread.subject?thread.peer:"";
    title.title=other.title=name(thread);
    document.title="Rewire · "+name(thread);
    field.setAttribute("aria-label","发给 "+thread.peer+" 的消息");
    field.placeholder="写给 "+thread.peer+"…";
    compose.hidden=false;
    if(change){
      const draft=drafts.get(current);
      field.value=draft?.text||"";
      if(draft)field.setSelectionRange(draft.begin,draft.end);
      welcome.hidden=true;feed.hidden=false;
      if(!thread.count)noMessages();
      sync();
    }
    controls();
    if(focus)(writable&&!phone?field:title).focus({preventScroll:true});
    list.querySelector("[aria-current]")?.scrollIntoView({block:"nearest"});
  }
  function leave(back=false){
    choice="";
    if(!current)return;
    setCurrent("");compose.hidden=true;
    title.textContent="聊天";title.title=other.textContent="";
    document.title="Rewire · 聊天";
    workspace?.leave(back);
  }
  el("dm-back").addEventListener("click",()=>leave(true));
  function noMessages(){
    feed.hidden=true;welcome.hidden=false;start.hidden=true;
    welcome.querySelector("h2").textContent="和 "+selected().peer+" 开始聊天";
  }
  function controls(){
    const attempt=pending.get(current);
    field.disabled=!writable;
    field.style.height="auto";
    field.style.height=Math.min(100,field.scrollHeight)+"px";
    send.disabled=!writable||!!attempt?.sending||!field.value.trim();
    send.setAttribute("aria-busy",String(!!attempt?.sending));
    hint(el("dm-note"),!writable?"当前设备仅可查看":attempt?.sending?"正在发送…":"");
    hint(el("dm-alert"),attempt?.error);
  }
  field.addEventListener("input",()=>{
    if(!pending.get(current)?.sending)pending.delete(current);
    saveDraft();controls();
  });
  function atEnd(){return feed.scrollHeight-feed.clientHeight-feed.scrollTop<42}
  function bottom(){
    feed.scrollTop=feed.scrollHeight;
    latest.hidden=true;
    markRead();
  }
  function markRead(){
    const row=selected();
    if(!row||!row.unread||!last||reading>=last||document.hidden||dialog.open||!feed.clientHeight||!atEnd())return;
    const token=generation;
    reading=last;
    request("read",{id:current,through:last}).then(()=>sync()).catch(()=>{
      if(token===generation)reading=0;
    });
  }
  feed.addEventListener("scroll",()=>{
    latest.hidden=atEnd();
    if(latest.hidden)markRead();
  });
  latest.addEventListener("click",bottom);
  function message(item){
    const mine=item.author===me;
    const node=make("article",mine?"dm-mine":"dm-theirs");
    const date=new Date(item.time*1000),time=make("time","",date.toLocaleString("zh-CN",{
      month:"numeric",day:"numeric",hour:"2-digit",minute:"2-digit",hour12:false
    }));
    time.dateTime=date.toISOString();
    node.setAttribute("aria-label",mine?"我":item.author);
    node.append(make("p","",item.text),time);
    return node;
  }
  async function history(back=false){
    const token=generation,row=selected();
    if(!row||(!back&&row.count<=last))return;
    const range=back?{before:first}:last?{after:last}:{};
    const batch=await request("history",{id:current,...range});
    if(token!==generation||!batch.messages.length)return;
    const keep=atEnd(),initial=!first,top=feed.scrollTop,height=feed.scrollHeight;
    feed.hidden=false;welcome.hidden=true;
    const nodes=batch.messages.map(message);
    if(back)messages.prepend(...nodes);else messages.append(...nodes);
    if(back||initial)first=batch.messages[0].number;
    older.hidden=first<=1;
    if(back){
      feed.scrollTop=top+feed.scrollHeight-height;
      return;
    }
    last=batch.messages.at(-1).number;
    if(initial||keep||batch.messages.at(-1).author===me)bottom();
    else latest.hidden=false;
    if(last<batch.count)dirty=true;
  }
  older.addEventListener("click",async()=>{
    older.disabled=true;
    try{await history(true)}catch{hint(state,"暂时无法读取历史，请重试。")}
    finally{older.disabled=false}
  });
  async function sync(){
    clearTimeout(timer);
    if(document.hidden)return;
    if(syncing){dirty=true;return}
    syncing=true;
    try{
      const inbox=await request("list",{revision});
      if(inbox){
        revision=inbox.revision;loaded=true;threads=inbox.threads;
        contacts=inbox.contacts;writable=inbox.writable;
        if(current&&!selected())leave();
        draw();
        if(current)controls();
        if(choice){
          const thread=threads.find(t=>t.id===choice);
          if(thread)open(thread);
          else if(!dirty)choice="";
        }
      }
      await history();
      hint(state,!contacts.length?"暂无其他用户":"");
      markRead();
    }catch(error){
      hint(state,error.explanation||"聊天连接中断，正在重试…");
    }finally{
      syncing=false;
      timer=setTimeout(sync,dirty?0:current?1300:2800);
      dirty=false;
    }
  }
  async function submit(){
    if(!current||send.disabled)return;
    const id=current,text=field.value;
    let attempt=pending.get(id);
    if(attempt?.text!==text)attempt={text,request:crypto.randomUUID()};
    attempt.sending=true;attempt.error="";
    pending.set(id,attempt);controls();
    try{
      await request("send",{id,text,request:attempt.request});
      pending.delete(id);
      if(drafts.get(id)?.text===text)drafts.delete(id);
      if(current===id&&field.value===text)field.value="";
      sync();
    }catch(error){
      attempt.error=error.explanation||"发送结果未确认，再次发送会核对原消息。";
    }finally{
      attempt.sending=false;
      if(current===id)controls();
      else draw();
    }
  }
  send.addEventListener("click",()=>{field.focus();submit()});
  field.addEventListener("keydown",event=>{
    if(touch||event.key!=="Enter"||event.shiftKey||event.isComposing||event.keyCode===229)return;
    event.preventDefault();
    if(!event.repeat)submit();
  });
  if(phone){
    const viewport=window.visualViewport;
    let frame;
    function fitPhone(){
      if(viewport&&Math.abs(viewport.scale-1)>.01)return;
      const style=document.documentElement.style;
      const keep=current&&atEnd();
      style.setProperty("--dm-height",(viewport?.height||innerHeight)+"px");
      style.setProperty("--dm-top",(viewport?.offsetTop||0)+"px");
      placePeers();
      if(current)controls();
      if(keep)bottom();
    }
    function resize(){
      if(!frame)frame=requestAnimationFrame(()=>{frame=0;fitPhone()});
    }
    viewport?.addEventListener("resize",resize);
    viewport?.addEventListener("scroll",resize);
    window.addEventListener("resize",resize);
    fitPhone();
  }else window.addEventListener("resize",()=>{if(current)controls()});
  window.addEventListener("online",sync);
  document.addEventListener("visibilitychange",sync);
  draw();sync();
  return {section,active,leave,focusTarget:()=>current&&(list.hidden?fold:list.querySelector("[aria-current]"))};
};
