// Shared desktop and touch directory. Session IDs select the same entries.
// Only the disclosure state belongs to the browser, never names or membership.
function createSessionGroups(){
  const menu=el("group-menu"),sheet=el("group-dialog"),form=el("group-form");
  const field=el("group-name"),destinations=el("group-destinations"),save=el("group-save");
  const cancel=el("group-cancel"),message=el("group-message");
  const titles={"create-group":"新建分组","rename-group":"重命名分组","move-group":"移动分组",
    "dissolve-group":"解散分组","group-session":phone?"移动到分组或项目":"移动到分组","order-row":"调整顺序"};
  if(phone)el("group-session").querySelector("span").textContent=titles["group-session"];
  const folded=new Set(),storage="rewire.collapsedGroups.v1";
  try{
    const saved=JSON.parse(localStorage.getItem(storage));
    if(Array.isArray(saved))for(const key of saved)if(typeof key==="string")folded.add(key);
  }catch{}
  let popup=null,edit=null,drag=null;
  function ordered(group,parent,items){
    const order=group.outline.orders?.[parent];
    if(!order)return items;
    const rank=new Map(order.map((key,i)=>[key,i]));
    return items.sort((a,b)=>(rank.get(a.id)??order.length)-(rank.get(b.id)??order.length));
  }
  function storeFolds(){
    try{localStorage.setItem(storage,JSON.stringify([...folded]))}catch{}
  }
  function hierarchy(group){
    const root={id:"",name:agentTitle(group),children:[],entries:[]};
    const nodes=new Map([["",root]]);
    for(const row of group.outline.folders)nodes.set(row.id,{...row,children:[],entries:[]});
    for(const node of nodes.values())if(node.id)nodes.get(node.parent).children.push(node);
    return {root,nodes};
  }
  function lineage(group,folder){
    const nodes=new Map(group.outline.folders.map(f=>[f.id,f])),chain=[];
    for(let node=nodes.get(folder);node;node=nodes.get(node.parent))chain.unshift(node);
    return chain;
  }
  function path(group,folder){
    return [agentTitle(group),...lineage(group,folder).map(f=>f.name)].join(" / ");
  }
  function unfold(group,folder){
    if(!folder)return;
    for(const node of lineage(group,folder))folded.delete(node.id);
    storeFolds();signature="";
  }
  function reveal(group,key){unfold(group,group?.outline?.members[key])}
  function canDrag(entry,group){
    return !!(canWrite&&entry&&!isArchived(entry)&&!inArchive&&group?.outline?.binding);
  }
  function canMove(entry,group=find(entry?.id)?.group){
    return canDrag(entry,group)&&group.outline.folders.length>0;
  }
  function canSort(entry,group=find(entry?.id)?.group){
    return phone&&canDrag(entry,group)&&hasSibling(group,entry.id,group.outline.members[entry.id]||"");
  }
  function hasSibling(group,key,parent){
    const {members,folders}=group.outline;
    return group.sessions.some(s=>s.id!==key&&(members[s.id]||"")===parent)||
      folders.some(f=>!f.project&&f.id!==key&&f.parent===parent);
  }
  function draggable(button){
    if(phone)return; // Touch scrolling should never start a drag.
    button.draggable=true;
    button.setAttribute("aria-keyshortcuts","Alt+ArrowUp Alt+ArrowDown");
    button.setAttribute("aria-description","拖动排序，或按住 Alt 用上下方向键移动");
  }

  function directoryTree(group){
    const tree=hierarchy(group);
    for(const entry of group.sessions)(tree.nodes.get(group.outline.members[entry.id])||tree.root).entries.push(entry);
    return tree;
  }
  function childrenOf(group,node){
    const rows=!node.id&&node.entries[0]?.main?
      [node.entries[0],...node.children,...node.entries.slice(1)]:[...node.children,...node.entries];
    const children=ordered(group,node.id,rows);
    if(!node.id)children.sort((a,b)=>Number(!!a.project)-Number(!!b.project));
    return children;
  }
  function moreButton(group,folder){
    const button=label("button","",folder?"group-more":"host-more");
    button.type="button";
    if(folder)button.dataset.manage=folder.id;
    else button.dataset.owner=hostId(group);
    button.dataset.tip="更多操作";
    button.setAttribute("aria-label",(folder?.name||agentTitle(group))+" 的更多操作");
    button.setAttribute("aria-controls","group-menu");
    button.setAttribute("aria-haspopup",handset?"dialog":"menu");
    button.setAttribute("aria-expanded","false");
    return button;
  }
  function draw(group,block,sessionRow){
    const {root}=directoryTree(group),owner=hostId(group);
    function contents(node,container,depth){
      for(const child of childrenOf(group,node)){
        if(!child.children){sessionRow(child,container,depth);continue}
        const project=child.project&&group.projects?.find(p=>p.id===child.id);
        const branch=label("div","","session-group"),head=label("div","","group-head");
        const expanded=!folded.has(child.id),toggle=label("button","","group-toggle");
        const body=label("div","","group-children");
        head.style.setProperty("--level",depth);
        head.dataset.machine=owner;
        toggle.type="button";toggle.dataset.folder=child.id;
        branchTitle(toggle,expanded,project?.icon||"folder",child.name);
        if(child.project)head.classList.add("project-head");
        if(project){
          branch.classList.add("project-tree");
          toggle.dataset.project=project.id;
        }
        toggle.setAttribute("aria-controls","branch-"+child.id);
        head.append(toggle);
        if(canWrite&&group.outline.binding){
          if(!child.project)draggable(toggle);
          head.append(moreButton(group,child));
        }
        branch.append(head,body);container.append(branch);
        body.id="branch-"+child.id;body.hidden=!expanded;
        body.setAttribute("role","group");body.setAttribute("aria-label",child.name);
        contents(child,body,depth+1);
        toggle.dataset.tip=child.name+(project?" · "+project.path:"");
        toggle.setAttribute("aria-label",toggle.dataset.tip);
        if(!expanded&&body.querySelector("[aria-current]"))head.classList.add("has-current");
        if(overview)overview.branch(toggle,owner,child.id);
        else if(!expanded&&body.querySelector(".spinner"))toggle.append(actionIcon("spinner","spinner"));
        if(project)projects.files(group,project,body);
        else if(!body.childElementCount){
          const empty=label("p",canWrite&&!phone?"拖入会话或点 ⋯":"暂无会话","group-empty");
          empty.style.setProperty("--level",depth+1);body.append(empty);
        }
      }
    }
    contents(root,block,0);
  }
  function toggleFolder(button){
    const key=button.dataset.folder;
    if(folded.has(key))folded.delete(key);else folded.add(key);
    storeFolds();signature="";drawPicker();
    picker.querySelector('[data-folder="'+key+'"]')?.focus({preventScroll:true});
  }

  function hideMenu(restore=false){
    if(!popup)return;
    const {button}=popup;
    popup=null;menu.hidden=true;
    if(handset&&actionSheet.open)actionSheet.close();
    button.setAttribute("aria-expanded","false");
    if(restore)button.focus({preventScroll:true});
  }
  function showMenu(button,last=false){
    const again=popup?.button===button;
    hideMenu();hideActions();hideAppMenu();
    if(again||posting)return;
    const owner=button.dataset.owner||button.parentElement.dataset.machine;
    const group=find(owner)?.group,folder=button.dataset.manage||"";
    if(!group)return;
    // A host can still show status without a writable outline, including legacy directories.
    const binding=group.outline?.binding,manage=canWrite&&!!binding;
    const row=folder&&group.outline?.folders.find(f=>f.id===folder);
    if(folder&&(!manage||!row))return;
    const nested=!!row&&!row.project;
    popup={button,owner,folder,binding,writable:canWrite};
    button.setAttribute("aria-expanded","true");
    menu.setAttribute("aria-label",button.getAttribute("aria-label"));
    for(const item of menu.querySelectorAll("[data-command]")){
      const op=item.dataset.command;
      if(op==="host-status")item.hidden=!!folder;
      else if(op==="session"){
        item.hidden=!canWrite;
        item.disabled=!group.ready||!group.createBinding;
      }
      else if(op==="project")item.hidden=!manage||!!folder;
      else if(op==="project-icon")item.hidden=!folder||nested;
      else if(op==="order-row")item.hidden=!phone||!nested||!hasSibling(group,folder,row.parent);
      else if(op==="create-group"){
        item.hidden=!manage;
        item.querySelector("span").textContent=nested?"新建子分组":"新建分组";
      }
      else item.hidden=!nested;
    }
    menu.hidden=false;
    if(handset){
      el("session-actions-title").textContent=row?.name||agentTitle(group);
      actionSheet.showModal();
    }else placeMenu(menu,button,last);
  }
  // Polling can replace the row while the pointer is moving into its menu.
  function restoreMenu(){
    if(!popup)return;
    const {owner,folder,binding}=popup,group=find(owner)?.group;
    if(!group||canWrite!==popup.writable||group.outline?.binding!==binding)return hideMenu();
    const button=[...picker.querySelectorAll('[aria-controls="group-menu"]')].find(b=>
      folder?b.dataset.manage===folder&&b.parentElement.dataset.machine===owner:b.dataset.owner===owner);
    if(!button?.offsetWidth)return hideMenu();
    popup.button=button;
    button.setAttribute("aria-expanded","true");
    menu.querySelector('[data-command="session"]').disabled=!group.ready||!group.createBinding;
    if(!handset)placeMenu(menu,button,false,false);
  }
  menu.addEventListener("keydown",e=>menuKeys(e,hideMenu));
  menu.addEventListener("click",e=>{
    const op=e.target.closest("[data-command]")?.dataset.command;
    if(!op||!popup||posting)return;
    const {owner,folder}=popup;
    hideMenu(true);
    if(op==="host-status")hostPage.show(owner);
    else if(op==="session"){hostPage.close();openCreate(owner,folder)}
    else if(op==="project")projects.open(owner);
    else if(op==="project-icon")projects.open(owner,folder);
    else open(op,owner,folder);
  });
  if(!handset){
    window.addEventListener("resize",()=>hideMenu());
    picker.addEventListener("scroll",()=>hideMenu(),{passive:true});
  }
  picker.addEventListener("click",e=>{
    const button=e.target.closest('[aria-controls="group-menu"]'),toggle=e.target.closest("[data-folder]");
    if(button)showMenu(button);
    if(toggle)toggleFolder(toggle);
  });
  picker.addEventListener("keydown",e=>{
    const button=e.target.closest('[aria-controls="group-menu"]'),toggle=e.target.closest("[data-folder]");
    if(button&&["ArrowDown","ArrowUp"].includes(e.key)){
      e.preventDefault();showMenu(button,e.key==="ArrowUp");
    }
    if(toggle&&["ArrowLeft","ArrowRight"].includes(e.key)){
      e.preventDefault();
      if((e.key==="ArrowRight")===folded.has(toggle.dataset.folder))toggleFolder(toggle);
    }
  });
  el("group-session").addEventListener("click",()=>{
    const entry=menuEntry;hideActions(true);
    if(canMove(entry))open("group-session",hostId(find(entry.id).group),"",entry);
  });
  el("sort-session").addEventListener("click",()=>{
    const entry=menuEntry;hideActions(true);
    if(canSort(entry))open("order-row",hostId(find(entry.id).group),"",entry);
  });

  // Use the same named anchors as a desktop drop, even for pinned sessions.
  // The first position means "before the first sibling", all others "after".
  function positions(group,parent,key){
    const rows=childrenOf(group,directoryTree(group).nodes.get(parent)).filter(r=>!r.project);
    const index=rows.findIndex(r=>r.id===key);
    edit.previous=index>0?rows[index-1].id:"";
    const others=rows.filter(r=>r.id!==key);
    edit.first=others[0]?.id;
    destinations.querySelectorAll("label").forEach(node=>node.remove());
    for(const sibling of [null,...others]){
      const row=label("label","","destination"),radio=document.createElement("input");
      radio.type="radio";radio.name="destination";radio.value=sibling?.id||"";
      radio.checked=radio.value===edit.previous;
      row.style.setProperty("--level",0);
      row.append(radio,sibling?sessionIcon(sibling.children?"folder":sibling.icon):actionIcon("chevron-up"),
        label("span",sibling?"排在「"+sibling.name+"」后":"排在最前"),actionIcon("check"));
      destinations.append(row);
    }
  }

  function choices(group,current,exclude){
    const {root}=hierarchy(group);
    destinations.querySelectorAll("label").forEach(node=>node.remove());
    function option(node,depth){
      if(node.id&&node.id===exclude)return; // A group cannot go below itself.
      const row=label("label","","destination"),radio=document.createElement("input");
      radio.type="radio";radio.name="destination";radio.value=node.id;
      radio.checked=node.id===current;
      row.style.setProperty("--level",depth);
      const project=node.project&&group.projects?.find(p=>p.id===node.id);
      row.append(radio,node.id?sessionIcon(project?.icon||"folder"):actionIcon("monitor"),
        label("span",node.id?node.name+(project?" · 项目":""):"主机下（不分组）"),actionIcon("check"));
      destinations.append(row);
      for(const child of ordered(group,node.id,node.children))option(child,depth+1);
    }
    option(root,0);
  }
  function open(op,owner,folder,session=null){
    const group=find(owner)?.group;
    if(posting||!canWrite||!group?.outline?.binding||sheet.open)return;
    const row=group.outline.folders.find(f=>f.id===folder);
    const naming=op==="create-group"||op==="rename-group",dissolving=op==="dissolve-group";
    const current=session?group.outline.members[session.id]||"":row?.parent||"";
    edit={op,owner,folder,session,current,binding:group.outline.binding,naming,dissolving,original:row?.name,error:""};
    el("group-title").textContent=op==="create-group"&&folder&&!row?.project?"新建子分组":titles[op];
    el("group-path").textContent=session?path(group,current)+" / "+session.name:path(group,folder);
    save.textContent=op==="create-group"?"新建":dissolving?"解散":naming?"保存":"移动";
    el("group-field").hidden=!naming;
    field.value=op==="rename-group"?row.name:"";
    destinations.hidden=naming||dissolving;
    if(op==="order-row")positions(group,current,session?.id||folder);
    else if(!destinations.hidden)choices(group,current,folder);
    validate();sheet.showModal();
    if(naming){field.focus();field.select()}
    else if(dissolving)cancel.focus();
    else destinations.querySelector(":checked")?.focus();
  }
  function validate(){
    if(!edit)return false;
    const {owner,op,folder,session,binding,current,naming,dissolving}=edit;
    const group=find(owner)?.group,folders=group?.outline?.folders;
    const stale=!canWrite||group?.outline?.binding!==binding||
      session&&!group.sessions.some(s=>s.id===session.id);
    let problem=stale?"会话或分组已变化，请关闭后重新选择。":edit.error;
    const name=field.value.trim(),parent=op==="create-group"?folder:current;
    if(!problem&&naming){
      if([...name].length>64||/[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]/u.test(name))problem="请使用不超过 64 个字符的单行名称。";
      else if(folders.some(f=>!f.project&&f.parent===parent&&f.name===name&&(op!=="rename-group"||f.id!==folder)))problem="这里已经有同名分组。";
    }
    const selected=destinations.querySelector(":checked")?.value;
    if(!problem&&op==="move-group"){
      const name=folders.find(f=>f.id===folder).name;
      if(folders.some(f=>!f.project&&f.id!==folder&&f.parent===selected&&f.name===name))problem="目标位置已有同名分组。";
    }
    const busy=!!posting;
    message.textContent=busy?"正在保存…":problem||(dissolving?"其中的会话和子分组将移到上一级，聊天记录会保留。":"");
    message.hidden=!message.textContent;
    save.disabled=busy||!!problem||(naming?!name||op==="rename-group"&&name===edit.original:
      op==="order-row"?!edit.first||selected===edit.previous:!dissolving&&selected===current);
    field.disabled=destinations.disabled=cancel.disabled=busy;
    return !save.disabled;
  }
  function cancelEdit(){if(!posting)sheet.close()}
  onBackdrop(sheet,cancelEdit);
  sheet.addEventListener("cancel",e=>{if(posting)e.preventDefault()});
  sheet.addEventListener("close",()=>{if(!sheet.open)edit=null});
  cancel.addEventListener("click",cancelEdit);
  form.addEventListener("input",()=>{if(edit)edit.error="";validate()});
  form.addEventListener("submit",e=>{
    e.preventDefault();
    if(!sheet.open||!validate())return;
    const {op,folder,owner,binding,session}=edit,name=field.value.trim();
    const destination=destinations.querySelector(":checked")?.value;
    if(op==="order-row"){
      move({owner,binding,item:session?.id||folder},edit.current,destination||edit.first,destination?"after":"before");
      return;
    }
    const detail=op==="create-group"?{parent:folder,name}:op==="rename-group"?{folder,name}:
      op==="group-session"?{session:session.id,folder:destination}:
      op==="move-group"?{folder,parent:destination}:{folder};
    sync({op,binding,...detail},owner);
  });

  function failed(text){
    if(edit&&sheet.open)edit.error=text;
    else notice(text);
  }
  function finish(packet,owner,ok,data){
    if(!ok){
      failed(({"group-exists":"上一级或目标位置已有同名分组，请先重命名。","group-cycle":"不能移动到自己的子分组。",
        "stale-group":"分组已变化，请重新选择。",archived:"会话已归档。",restricted:"此设备仅可查看会话。"
      })[data.reason]||"分组未更新，请核对会话列表。");
      return;
    }
    const group=find(owner)?.group,{outline,folder}=data;
    if(!data.ok||data.owner!==owner||!outline?.binding||!Array.isArray(outline.folders)||
        !outline.members||group?.outline?.binding!==packet.binding)throw Error();
    if(packet.op==="order-row"){
      const keys=outline.orders?.[packet.parent],at=keys?.indexOf(packet.item);
      if(data.item!==packet.item||!Number.isInteger(at)||at<0||
          (packet.edge==="inside"?at!==keys.length-1:keys[at+(packet.edge==="before"?1:-1)]!==packet.anchor))throw Error();
      group.outline=outline;
      if(sheet.open){sheet.close();edit=null}
      unfold(group,packet.parent);
      drawPicker();
      const moved=picker.querySelector('[data-session="'+packet.item+'"],[data-folder="'+packet.item+'"]');
      moved?.scrollIntoView({block:"nearest"});
      return;
    }
    if(packet.session&&(outline.members[packet.session]||"")!==packet.folder)throw Error();
    if(sheet.open)sheet.close();
    edit=null;
    const removed=packet.op==="dissolve-group";
    if(removed){folded.delete(folder);storeFolds()}
    group.outline=outline;
    if(foldedHosts.has(owner)){setHostFold(owner,false);signature=""}
    if(!removed)unfold(group,folder);
    drawPicker();
    const target=packet.session?picker.querySelector('[data-session="'+packet.session+'"]'):
      picker.querySelector('[data-folder="'+folder+'"]');
    target?.scrollIntoView({block:"nearest"});
    const destination=outline.folders.find(f=>f.id===folder);
    if(packet.session)notice(destination?"已移到「"+destination.name+"」":"已移回主机下");
    if(removed)notice("已解散分组，内容已移到上一级");
  }

  // A relative drop names both rows. Never send DOM indices, which differ
  // across filtered, collapsed and concurrently refreshed directories.
  function sourceFor(button){
    if(!button?.draggable||posting||inArchive||!canWrite)return;
    const owner=button.closest(".agent-block").dataset.machine,group=find(owner)?.group;
    const item=button.dataset.session||button.dataset.folder;
    if(!group?.outline?.binding||!item)return;
    return {owner,item,binding:group.outline.binding,button};
  }
  function parentOf(row){return row.closest(".group-children")?.id.slice("branch-".length)||""}
  function rowId(row){
    if(!row||row.matches(".project-tree"))return "";
    if(row.matches(".session-group"))return row.querySelector(".group-toggle").dataset.folder;
    return (row.matches(".session-item")?row:row.querySelector(".session-item"))?.dataset.session||"";
  }
  function rowOf(button){
    return button.closest(".session-row")||(button.dataset.folder?button.closest(".session-group"):button);
  }
  function move(source,parent,anchor,edge){
    sync({op:"order-row",binding:source.binding,item:source.item,parent,anchor,edge},source.owner);
  }
  picker.addEventListener("keydown",e=>{
    if(!e.altKey||e.ctrlKey||e.metaKey||e.shiftKey||!["ArrowUp","ArrowDown"].includes(e.key))return;
    const source=sourceFor(e.target);
    if(!source)return;
    e.preventDefault();
    const row=rowOf(source.button),up=e.key==="ArrowUp";
    const anchor=rowId(up?row.previousElementSibling:row.nextElementSibling);
    if(anchor)move(source,parentOf(row),anchor,up?"before":"after");
  });

  let marker=null,scrollFrame=0,scrollSpeed=0;
  function clearDrop(){
    if(marker){
      marker.removeAttribute("data-drop");
      marker.style.removeProperty("--drop-start");
    }
    marker=null;
  }
  function endDrag(){
    if(!drag)return;
    drag.button.classList.remove("drag-source");
    drag=null;clearDrop();
    cancelAnimationFrame(scrollFrame);scrollSpeed=scrollFrame=0;
    picker.classList.remove("sorting");
    // Process any list changes deferred while the user held the mouse down.
    queueMicrotask(drawPicker);
  }
  function scrollRail(){
    scrollFrame=0;
    if(!drag||!scrollSpeed)return;
    const before=picker.scrollTop;
    picker.scrollTop+=scrollSpeed;
    if(before!==picker.scrollTop)scrollFrame=requestAnimationFrame(scrollRail);
  }
  function autoScroll(y){
    const box=picker.getBoundingClientRect(),distance=Math.min(y-box.top,box.bottom-y);
    scrollSpeed=distance<32?(y<box.top+32?-1:1)*Math.ceil((32-distance)/5):0;
    if(scrollSpeed&&!scrollFrame)scrollFrame=requestAnimationFrame(scrollRail);
  }
  picker.addEventListener("dragstart",e=>{
    drag=sourceFor(e.target.closest("button[draggable=true]"));
    if(!drag)return;
    hideMenu();hideActions();
    if(!undoEntry)archiveNotice.hidden=true;
    e.dataTransfer.effectAllowed="move";
    e.dataTransfer.setData("application/x-rewire-session",drag.item);
    const source=drag;
    requestAnimationFrame(()=>{
      if(drag!==source)return;
      picker.classList.add("sorting");
      source.button.classList.add("drag-source");
    });
  });
  function dropTarget(e){
    if(!drag||posting||!canWrite||inArchive)return;
    if(find(drag.owner)?.group.outline?.binding!==drag.binding)return;
    const block=e.target.closest(".agent-block");
    if(block?.dataset.machine!==drag.owner)return;
    const row=e.target.closest(".session-row,.group-head,.group-empty,.node-label,.session-item");
    if(!row)return;
    const source=rowOf(drag.button);
    if(source.contains(row))return;
    if(row.matches(".project-head")){
      return {target:row,parent:row.querySelector(".group-toggle").dataset.folder,anchor:"",edge:"inside"};
    }
    if(row.matches(".node-label,.group-empty")){
      return {target:row,parent:parentOf(row),anchor:"",edge:"inside"};
    }
    const box=row.getBoundingClientRect(),ratio=(e.clientY-box.top)/box.height;
    const head=row.matches(".group-head");
    const target=head?row.parentElement:row.closest(".session-row")||row;
    const anchor=rowId(target);
    if(!anchor||anchor===drag.item)return;
    if(head&&ratio>=.23&&ratio<=.77)return {target:row,parent:anchor,anchor:"",edge:"inside"};
    const edge=ratio<.5?"before":"after";
    if((edge==="before"?target.previousElementSibling:target.nextElementSibling)===source)return;
    return {target,parent:parentOf(target),anchor,edge};
  }
  picker.addEventListener("dragover",e=>{
    if(!drag)return;
    autoScroll(e.clientY);
    const to=dropTarget(e);
    if(!to){clearDrop();return}
    e.preventDefault();e.dataTransfer.dropEffect="move";
    if(marker!==to.target){
      clearDrop();marker=to.target;
      if(to.edge!=="inside"){
        const button=marker.matches(".session-item")?marker:marker.querySelector(".group-toggle,.session-item");
        marker.style.setProperty("--drop-start",getComputedStyle(button).paddingLeft);
      }
    }
    marker.dataset.drop=to.edge;
  });
  picker.addEventListener("dragleave",e=>{
    if(!picker.contains(e.relatedTarget)){scrollSpeed=0;clearDrop()}
  });
  picker.addEventListener("drop",e=>{
    if(!drag)return;
    e.preventDefault();
    const to=dropTarget(e),source=drag;
    endDrag();
    if(to)move(source,to.parent,to.anchor,to.edge);
    else if(find(source.owner)?.group.outline?.binding!==source.binding)notice("列表已变化，请重新拖动");
  });
  document.addEventListener("dragend",endDrag);
  window.addEventListener("blur",endDrag);
  return {draw,moreButton,canMove,canSort,canDrag,draggable,dragging:()=>!!drag,hideMenu,restoreMenu,path,reveal,validate,finish,failed,
    isEdit:op=>Object.hasOwn(titles,op)};
}
