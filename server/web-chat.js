(()=>{
const el=id=>document.getElementById(id);
async function sessionFetch(options){
  const response=await fetch("/node/sessions",{...options,credentials:"same-origin"});
  if((response.status===401||response.status===403)&&response.headers?.get("X-Rewire-Login")==="required"){
    window.dispatchEvent(new Event("rewire-sign-in"));
    throw Error("请重新登录");
  }
  return response;
}
const room=el("session"),picker=el("session-list");
const list=el("history"),input=el("question"),send=el("send"),note=el("send-note"),warn=el("room-warning");
const title=el("room-title"),sub=el("room-sub");
const phone=!!navigator.userAgentData?.mobile||/Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent)||
  (navigator.platform==="MacIntel"&&navigator.maxTouchPoints>1);
let canWrite=null;
const narrow=matchMedia("(max-width:739px)");
// Keep desktop keyboard shortcuts when the window is narrow.
const handset=phone&&(narrow.matches||Math.min(screen.width||innerWidth,screen.height||innerHeight)<740);
const opener=el(handset?"phone-session":"picker-open");
const phonePicker=el("phone-picker");
const singleColumn=()=>handset||narrow.matches;
const template=el("context-template");
template.replaceWith(template.content.cloneNode(true));
const start=el("new-context"),dialog=el("context-dialog");
let confirmation=null;
function available(){
  return canWrite&&!isArchived()&&!posting&&view?.id===id&&target?.group.ready&&!view.pending&&!view.control?.busy&&view.stored
    &&!!view.binding&&!!view.revision&&view.canStartContext===true;
}
function targetName(){return agentTitle(target.group)+" · "+target.entry.name}
function current(c){
  return c&&available()&&id===c.id&&view.binding===c.binding&&view.revision===c.revision&&targetName()===c.name;
}
function dismiss(){
  confirmation=null;
  if(dialog.open)dialog.close();
}
function openContext(){
  if(!available()||dialog.open)return;
  confirmation={id,binding:view.binding,revision:view.revision,name:targetName()};
  el("context-target").textContent=confirmation.name;
  mobile?.close();closePanel();
  dialog.showModal();
}
start.addEventListener("click",openContext);
el("context-cancel").addEventListener("click",dismiss);
dialog.addEventListener("cancel",()=>{confirmation=null});
el("context-confirm").addEventListener("click",()=>{
  const c=confirmation;
  if(!current(c)||!dialog.open){dismiss();return}
  dismiss();
  sync({op:"new-context",binding:c.binding,revision:c.revision});
});
const storageKey="rewire.tab.session.v1";
// Remember only the selected id across a refresh. Text lives in this page, per session.
const drafts=new Map(),unconfirmed=new Map(),labels=new Map();
const missingSend="尚未查到发送记录。重发相同内容会沿用原请求编号。";
const uncertainSend="发送结果暂未确认，正在核对记录。";
let id="",view=null,groups=[],target=null,posting=false,issue="",cycle=0,poll;
let autoChoose=true,signature="",pickerAction=null;
let direct=null,showChats=false;
const archiveOpen=el("archive-open"),archiveBack=el("archive-back"),restore=el("archive-restore");
const archiveMenu=el("archive-menu"),archiveAction=el("archive-action"),archiveNotice=el("archive-notice");
const pinAction=el("pin-action"),actionSheet=el("session-actions");
const appMore=el("app-more"),appMenu=el("app-menu");
let inArchive=false,menuEntry=null,menuOutline=null,undoEntry=null,noticeTimer;
function isArchived(entry=target?.entry){return entry?.archivedAt!=null}
function directory(group){return group.sessions.concat(group.archivedSessions||[])}
function movable(entry){return canWrite&&entry&&!entry.main&&!!entry.archiveBinding}
function pinnable(entry){return phone&&canWrite&&entry&&!isArchived(entry)&&!!entry.pinBinding}
function hasActions(entry,group){return movable(entry)||pinnable(entry)||grouping.canMove(entry,group)||grouping.canSort(entry,group)}
function working(entry){return entry.busy||entry.waiting||entry.pending}
function showArchive(open){
  projects.preview.close();hideActions();
  if(open)direct?.leave();
  if(direct&&!handset)direct.section.hidden=open;
  inArchive=open;
  picker.scrollTop=0;
  drawPicker();
  if(handset&&open&&el("phone-home").contains(picker))archiveBack.scrollIntoView({block:"nearest"});
  (open?archiveBack:archiveOpen).focus({preventScroll:true});
}
function hideAppMenu(refocus=false){
  if(appMenu.hidden)return;
  appMenu.hidden=true;
  appMore.setAttribute("aria-expanded","false");
  if(refocus)appMore.focus({preventScroll:true});
}
function menuItems(menu){return [...menu.querySelectorAll('[role="menuitem"]:not([hidden]):not(:disabled)')]}
function openAppMenu(last=false){
  hideActions();
  appMenu.hidden=false;
  appMore.setAttribute("aria-expanded","true");
  menuItems(appMenu).at(last?-1:0).focus({preventScroll:true});
}
appMore.addEventListener("click",()=>appMenu.hidden?openAppMenu():hideAppMenu(true));
appMore.addEventListener("keydown",e=>{
  if(e.key!=="ArrowDown"&&e.key!=="ArrowUp")return;
  e.preventDefault();openAppMenu(e.key==="ArrowUp");
});
function menuKeys(e,close){
  if(e.key==="Tab"){close(true);return}
  if(e.key===" "&&e.target.matches("a")){e.preventDefault();e.target.click();return}
  if(!["ArrowUp","ArrowDown","Home","End"].includes(e.key))return;
  e.preventDefault();
  const items=menuItems(e.currentTarget),step=e.key==="ArrowUp"?-1:1;
  if(!items.length)return;
  const index=e.key==="Home"?0:e.key==="End"?items.length-1:(items.indexOf(e.target)+step+items.length)%items.length;
  items[index].focus({preventScroll:true});
}
appMenu.addEventListener("keydown",e=>menuKeys(e,hideAppMenu));
if(!handset)archiveMenu.addEventListener("keydown",e=>menuKeys(e,hideActions));
appMenu.addEventListener("click",e=>{
  if(e.target.closest('[role="menuitem"]'))hideAppMenu(true);
},true);
function hideActions(refocus=false){
  if(!menuEntry)return;
  const button=picker.querySelector('.session-more[aria-expanded="true"]');
  menuEntry=menuOutline=null;archiveMenu.hidden=true;
  button?.setAttribute("aria-expanded","false");
  button?.parentNode.classList.remove("menu-open");
  if(actionSheet.open)actionSheet.close();
  if(refocus)button?.focus({preventScroll:true});
}
function updateArchiveAction(entry){
  archiveAction.disabled=!!working(entry);
  el("archive-hint").hidden=archiveAction.hidden||!archiveAction.disabled;
}
function openActions(button,last=false){
  const {entry,group}=find(button.dataset.actions)||{};
  const same=menuEntry?.id===entry?.id;
  hideActions();
  if(same||!hasActions(entry)||posting)return;
  menuEntry=entry;
  menuOutline=group.outline?.binding;
  button.setAttribute("aria-expanded","true");
  button.parentNode.classList.add("menu-open");
  const archived=isArchived(entry);
  el("group-session").hidden=!grouping.canMove(entry,group);
  el("sort-session").hidden=!grouping.canSort(entry,group);
  pinAction.hidden=!pinnable(entry);
  if(!pinAction.hidden)pinAction.replaceChildren(svgIcon("session-icon-pin"),entry.pinOrder>0?"取消置顶":"置顶会话");
  archiveAction.hidden=!movable(entry);
  archiveAction.replaceChildren(actionIcon(archived?"reset":"archive"),archived?"移回列表":"归档会话");
  updateArchiveAction(entry);
  archiveMenu.hidden=false;
  if(handset){
    el("session-actions-title").textContent=entry.name;
    actionSheet.showModal();
    return;
  }
  placeMenu(archiveMenu,button,last);
}
function placeMenu(menu,button,last=false,focus=true){
  const rect=button.getBoundingClientRect(),width=menu.offsetWidth,height=menu.offsetHeight;
  menu.style.left=Math.max(6,Math.min(rect.left,innerWidth-width-6))+"px";
  menu.style.top=Math.max(6,rect.bottom+height+10>innerHeight?rect.top-height-4:rect.bottom+4)+"px";
  if(focus)menuItems(menu).at(last?-1:0)?.focus({preventScroll:true});
}
function notice(message,undo=null){
  clearTimeout(noticeTimer);
  undoEntry=undo;
  archiveNotice.querySelector("span").textContent=message;
  el("archive-undo").hidden=!undo;
  archiveNotice.hidden=false;
  noticeTimer=setTimeout(()=>{archiveNotice.hidden=true;undoEntry=null},6500);
}
function moveSession(entry){
  hideActions();
  if(!movable(entry)||posting)return;
  const latest=find(entry.id)?.entry;
  // The user may press Undo before the first directory refresh returns.
  if(!latest||(entry!==undoEntry&&latest.archiveBinding!==entry.archiveBinding)){
    notice("会话已变化，请重新选择");return;
  }
  if(working(latest)){notice("请等任务结束后再归档");return}
  archiveNotice.hidden=true;
  sync({op:isArchived(entry)?"unarchive":"archive",binding:entry.archiveBinding},entry.id);
}
archiveOpen.addEventListener("click",()=>showArchive(true));
archiveBack.addEventListener("click",()=>showArchive(false));
pinAction.addEventListener("click",()=>{
  const entry=menuEntry;
  hideActions(true);
  if(!pinnable(entry)||posting)return;
  sync({op:entry.pinOrder>0?"unpin":"pin",binding:entry.pinBinding},entry.id);
});
archiveAction.addEventListener("click",()=>moveSession(menuEntry));
el("archive-undo").addEventListener("click",()=>moveSession(undoEntry));
restore.addEventListener("click",()=>{if(isArchived())moveSession(target.entry)});
if(!handset){
  picker.addEventListener("scroll",()=>hideActions(),{passive:true});
  window.addEventListener("resize",()=>hideActions());
}
const editSession=el("edit-session"),menuAppearance=el("menu-appearance");
const appearance=el("appearance-dialog"),nameField=el("appearance-name"),iconGrid=el("appearance-icons");
const symbols=new Map([...document.querySelectorAll("symbol[data-icon]")].map(s=>[s.dataset.icon,s]));
const iconGroups=el("appearance-groups"),uploadIcon=el("appearance-upload"),fileIcon=el("appearance-file");
const customIcon=el("appearance-custom"),previewIcon=el("appearance-preview");
const moreIcons=el("appearance-more"),iconPicker=el("appearance-picker");
const categories=[...new Set([...symbols.values()].map(s=>s.dataset.group))];
let editing=null;
function isPhoto(key){
  return typeof key==="string"&&key.length===6919&&/^rgba36:[A-Za-z0-9+/]{6912}$/.test(key);
}
function sessionIcon(key){
  if(isPhoto(key)){
    const canvas=document.createElement("canvas");
    canvas.setAttribute("aria-hidden","true");canvas.className="session-symbol";
    canvas.width=canvas.height=36;
    const ctx=canvas.getContext("2d");
    if(ctx){
      const image=ctx.createImageData(36,36),bytes=atob(key.slice(7));
      for(let i=0;i<bytes.length;i++)image.data[i]=bytes.charCodeAt(i);
      ctx.putImageData(image,0,0);
      return canvas;
    }
  }
  return svgIcon((symbols.get(key)||symbols.get("chat")).id,"session-symbol");
}
function svgIcon(id,cls){
  const svg=document.createElementNS("http://www.w3.org/2000/svg","svg");
  const use=document.createElementNS(svg.namespaceURI,"use");
  use.setAttribute("href","#"+id);
  svg.setAttribute("aria-hidden","true");
  if(cls)svg.setAttribute("class",cls);
  svg.append(use);
  return svg;
}
function actionIcon(key,cls){return svgIcon("rw-"+key,cls)}
function branchTitle(button,expanded,icon,title){
  button.classList.add("tree-toggle");
  button.setAttribute("aria-expanded",String(expanded));
  button.append(actionIcon("chevron-down","tree-arrow"),sessionIcon(icon),label("span",title,"pick-name"));
}
function editable(){
  return !!(canWrite&&!isArchived()&&!posting&&view?.id===id&&view.binding&&Number.isSafeInteger(target?.entry.appearanceVersion));
}
function matchesName(entry,name){return entry.name===name||entry.key===name}
function checkAppearance(){
  if(!editing)return false;
  const c=editing,name=nameField.value.trim();
  const group=c.owner&&find(c.owner)?.group,creating=posting==="create";
  const stale=c.owner?(!canWrite||!group?.ready||group.createBinding!==c.binding||
    (c.folder&&group.outline?.binding!==c.outlineBinding))
    :!editable()||id!==c.id||view.binding!==c.binding||target.entry.appearanceVersion!==c.version;
  const matches=group?directory(group).filter(item=>matchesName(item,name)):[];
  c.existing=matches.length===1?matches[0]:null;
  const count=[...name].length;
  el("appearance-count").textContent=count+" / 64";
  const invalid=!name||count>64||/[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]/u.test(name);
  const note=el("appearance-note");
  note.textContent=creating?"正在新建会话…":stale?"连接、分组或会话已变化，请取消后重新打开。":!name?"请输入会话名称。":invalid?"请使用不超过 64 个字符的单行名称。":
    c.loading?"正在处理图片…":isArchived(c.existing)?"「"+c.existing.name+"」已归档，可打开查看。":c.existing?"已存在「"+c.existing.name+"」，可直接打开，原图标不变。":
    matches.length?"有多个同名会话，请换个名称。":c.error||"";
  nameField.setAttribute("aria-invalid",String(invalid));
  nameField.disabled=el("appearance-close").disabled=el("appearance-cancel").disabled=creating;
  const busy=c.loading||stale||creating||matches.length>0;
  uploadIcon.disabled=customIcon.disabled=moreIcons.disabled=busy;
  for(const button of iconGroups.children)button.disabled=busy;
  for(const button of iconGrid.children)button.disabled=busy;
  el("appearance-save").textContent=c.existing?"打开会话":c.owner?"新建":"保存";
  el("appearance-save").disabled=c.loading||stale||invalid||!!posting||matches.length>1||(!c.owner&&name===c.name&&c.icon===c.originalIcon);
  return !el("appearance-save").disabled;
}
function selectIcon(key){
  editing.icon=key;
  editing.error="";
  previewIcon.replaceChildren(sessionIcon(key));
  for(const button of iconGrid.children)button.setAttribute("aria-pressed",String(button.dataset.icon===key));
  customIcon.setAttribute("aria-pressed",String(key===editing.custom));
  checkAppearance();
}
function drawIcons(){
  const {expanded,group,icon,custom}=editing;
  iconPicker.classList.toggle("compact",!expanded);
  moreIcons.setAttribute("aria-expanded",String(expanded));
  moreIcons.querySelector("span").textContent=expanded?"收起":"更多图标";
  iconGroups.hidden=!expanded;
  uploadIcon.hidden=!expanded&&!!custom;
  for(const b of iconGroups.children)b.setAttribute("aria-pressed",String(b.dataset.group===group));
  const keys=[...symbols.keys()];
  const visible=expanded?keys.filter(k=>symbols.get(k).dataset.group===group):keys.slice(0,7);
  if(!expanded&&symbols.has(icon)&&!visible.includes(icon))visible[6]=icon;
  iconGrid.replaceChildren();
  for(const key of visible){
    const symbol=symbols.get(key);
    const button=document.createElement("button");
    button.type="button";button.dataset.icon=key;
    button.title=symbol.dataset.title;
    button.setAttribute("aria-label",symbol.dataset.title);
    button.setAttribute("aria-pressed",String(editing.icon===key));
    button.append(sessionIcon(key));
    button.addEventListener("click",()=>selectIcon(key));iconGrid.append(button);
  }
  checkAppearance();
}
moreIcons.addEventListener("click",()=>{
  editing.expanded=!editing.expanded;
  drawIcons();
});
for(const group of categories){
  const b=document.createElement("button");
  b.type="button";b.textContent=group;b.dataset.group=group;
  b.addEventListener("click",()=>{editing.group=group;drawIcons()});iconGroups.append(b);
}
function setCustom(key){
  editing.custom=key;
  customIcon.hidden=!key;
  customIcon.replaceChildren();
  if(key)customIcon.append(sessionIcon(key));
  const action=key?"更换图片":"上传图标";
  uploadIcon.querySelector("span").textContent=action;
  uploadIcon.setAttribute("aria-label",action);
  uploadIcon.hidden=!editing.expanded&&!!key;
}
async function thumbnail(file){
  if(file.size>5*1024*1024)throw Error("请选择不超过 5 MB 的图片。");
  const head=String.fromCharCode(...new Uint8Array(await file.slice(0,12).arrayBuffer()));
  const type=head.startsWith("\x89PNG\r\n\x1a\n")?"image/png":
    head.startsWith("\xff\xd8\xff")?"image/jpeg":head.startsWith("RIFF")&&head.slice(8)==="WEBP"?"image/webp":null;
  if(!type)throw Error("请选择 PNG、JPG 或 WebP 图片。");
  // Decode from the selected file in this browser. No original bytes or filename enter a request.
  const image=await createImageBitmap(new Blob([file],{type})).catch(()=>{throw Error("无法读取图片，请换一张图片。")});
  try{
    const {width:w,height:h}=image;
    if(!w||!h||w>8192||h>8192||w*h>24000000)throw Error("图片尺寸过大，请换一张图片。");
    const side=Math.min(w,h),canvas=document.createElement("canvas");
    canvas.width=canvas.height=36;
    const ctx=canvas.getContext("2d");
    ctx.imageSmoothingQuality="high";
    ctx.drawImage(image,(w-side)/2,(h-side)/2,side,side,0,0,36,36);
    const {data}=ctx.getImageData(0,0,36,36);
    if(!data.some((v,i)=>i%4===3&&v))throw Error("图标完全透明，请换一张图片。");
    return "rgba36:"+btoa(String.fromCharCode(...data));
  }finally{image.close()}
}
uploadIcon.addEventListener("click",()=>fileIcon.click());
customIcon.addEventListener("click",()=>{if(editing?.custom)selectIcon(editing.custom)});
fileIcon.addEventListener("change",async()=>{
  const file=fileIcon.files[0],draft=editing;
  fileIcon.value="";
  if(!file||!draft||draft.loading||!appearance.open)return;
  draft.loading=true;draft.error="";checkAppearance();
  try{
    const key=await thumbnail(file);
    if(editing!==draft||!appearance.open)return;
    setCustom(key);selectIcon(key);
  }catch(e){
    draft.error=e.message||"图片处理失败，请重试。";
  }finally{
    draft.loading=false;
    if(editing===draft&&appearance.open)checkAppearance();
  }
});
function openAppearance(){
  if(!editable()||appearance.open)return;
  const {name,icon,appearanceVersion}=target.entry;
  openIdentity(target.group,{id,binding:view.binding,version:appearanceVersion,name,icon});
}
function openCreate(owner,folder=""){
  const group=find(owner)?.group;
  if(!canWrite||posting||appearance.open||!group?.ready||!group.createBinding)return;
  let n=2,name;
  do{name="会话 "+String(n++).padStart(2,"0")}while(directory(group).some(item=>matchesName(item,name)));
  openIdentity(group,{owner,binding:group.createBinding,name,icon:"chat",folder,outlineBinding:group.outline?.binding});
}
function openIdentity(group,draft){
  const {name,icon}=draft;
  editing={...draft,originalIcon:icon,loading:false,
    expanded:false,group:symbols.get(icon)?.dataset.group||categories[0]};
  el("appearance-title").textContent=draft.owner?"新建会话":"名称和图标";
  const agent=el("appearance-agent");
  agent.textContent=agent.title=draft.folder?grouping.path(group,draft.folder):agentTitle(group);
  nameField.value=name;
  setCustom(isPhoto(icon)?icon:null);
  drawIcons();
  selectIcon(icon);
  mobile?.close();closePanel();
  appearance.showModal();
  el("appearance-body").scrollTop=0;
  el("appearance-title").focus({preventScroll:true});
}
// Match the model sheet. A click in the sheet's own padding isn't a dismissal.
function onBackdrop(sheet,close){
  sheet.addEventListener("click",e=>{
    if(e.target!==sheet)return;
    const box=sheet.getBoundingClientRect();
    if(e.clientY<box.top||e.clientY>box.bottom||e.clientX<box.left||e.clientX>box.right)close();
  });
}
onBackdrop(appearance,()=>{if(posting!=="create")appearance.close()});
el("appearance-title").addEventListener("keydown",e=>{
  if(e.key!=="Enter"||e.isComposing||e.repeat||e.ctrlKey||e.altKey||e.metaKey||e.shiftKey)return;
  e.preventDefault();
  if(!el("appearance-save").disabled)el("appearance-form").requestSubmit(el("appearance-save"));
});
editSession.addEventListener("click",openAppearance);
menuAppearance.addEventListener("click",openAppearance);
nameField.addEventListener("input",()=>{if(editing)editing.error="";checkAppearance()});
appearance.addEventListener("cancel",event=>{if(posting==="create")event.preventDefault()});
appearance.addEventListener("close",()=>{if(!appearance.open)editing=null});
for(const key of ["appearance-cancel","appearance-close"])el(key).addEventListener("click",()=>appearance.close());
el("appearance-form").addEventListener("submit",event=>{
  event.preventDefault();
  if(!appearance.open||!checkAppearance())return;
  const {binding,version,icon,owner,existing}=editing;
  const name=nameField.value.trim();
  if(existing){appearance.close();inArchive=isArchived(existing);drawPicker();choose(existing.id);return}
  if(owner){
    const {folder,outlineBinding}=editing;
    sync({op:"create-session",binding,name,icon,...(folder?{folder,outlineBinding}:{})},owner);
    return;
  }
  editing=null;appearance.close();
  sync({op:"appearance",binding,appearanceVersion:version,name,icon});
});
function readChoice(){
  try{
    const saved=sessionStorage.getItem(storageKey);
    return /^node_[0-9a-f]{56}$/.test(saved)?saved:"";
  }catch{return ""}
}
function rememberDraft(edited=false){
  if(!id)return;
  const value=input.value;
  const mixed=media.snapshot();
  if(!value&&!mixed){drafts.delete(id);return}
  // Keep the same object when only the selection moves. A fresh edit, even
  // of the same text, must survive a late acknowledgement for an old send.
  let draft=drafts.get(id);
  if(edited||draft?.value!==value){
    draft={value};
    drafts.set(id,draft);
  }
  draft.start=input.selectionStart;draft.end=input.selectionEnd;
  draft.direction=input.selectionDirection;draft.top=input.scrollTop;
  if(mixed)Object.assign(draft,mixed);
  return draft;
}
function setChoice(value){
  if(value)home?.close();
  progress.clear();
  media.leave();rememberDraft();
  mobile?.close();dismiss();closePanel();
  if(appearance.open)appearance.close();
  id=value;view=null;posting=false;issue="";
  expandQueue(false);lastQueue="";queueRows.replaceChildren();
  const draft=drafts.get(id);
  input.value=draft?.value||"";
  media.restore(draft);
  clearTimeout(poll);cycle++;
  list.replaceChildren();
  size();
  if(draft&&!draft.parts){
    const restore=()=>{
      input.setSelectionRange(draft.start,draft.end,draft.direction);
      input.scrollTop=draft.top;
    };
    restore();
    // A touch on the picker may collapse the restored range at the end of
    // the click. Do not override a subsequent switch, edit or user focus.
    requestAnimationFrame(()=>{
      if(id===value&&drafts.get(id)===draft&&document.activeElement!==input)restore();
    });
  }else input.scrollTop=0;
  try{if(id)sessionStorage.setItem(storageKey,id)}catch{}
}
function find(key){
  for(const group of groups){
    const entry=directory(group).find(row=>row.id===key);
    if(entry)return {group,entry};
  }
  return null;
}
// Preserve both ends of long host names, including the distinguishing suffix.
// Keep the natural flex basis independent of the shortened visible text.
let hostLabel="",measure;
function fitHostLabel(){
  if(handset||!hostLabel||!sub.clientWidth)return;
  measure??=document.createElement("canvas").getContext("2d");
  if(!measure)return;
  measure.font=getComputedStyle(sub).font;
  const width=Math.ceil(measure.measureText(hostLabel).width)+1;
  if(sub.style.getPropertyValue("--host-width")!==width+"px")sub.style.setProperty("--host-width",width+"px");
  const available=sub.clientWidth+.5;
  const fits=text=>measure.measureText(text).width<=available;
  let text=hostLabel;
  if(!fits(text)){
    const letters=Array.from(text);
    for(let n=Math.min(letters.length-1,64);n>1;n--){
      text=letters.slice(0,n>>1).join("")+"…"+letters.slice(-Math.ceil(n/2)).join("");
      if(fits(text))break;
    }
  }
  if(sub.textContent!==text)sub.textContent=text;
}
if(!handset&&typeof ResizeObserver!=="undefined")new ResizeObserver(fitHostLabel).observe(sub);
function heading(name,detail,status=""){
  el("room-status").textContent=status;
  title.textContent=title.dataset.tip=name;
  title.classList.toggle("selected",target?.entry.id===id);
  if(handset){
    el("phone-name").textContent=name;
    opener.setAttribute("aria-label",name+"，切换会话");
  }else if(target?.entry.id===id)title.prepend(sessionIcon(target.entry.icon));
  if(hostLabel!==detail){
    sub.textContent=hostLabel=detail;
    sub.setAttribute("aria-label",detail);
    fitHostLabel();
  }
  sub.dataset.tip=detail;
  if(!direct?.active())document.title="Rewire · "+name;
}
const strip=el("session-control"),togglePause=el("toggle-pause"),queue=el("call-queue"),showCalls=el("show-calls");
const queueRows=el("queue-rows"),activity=el("phone-processing");
let lastQueue="";
function keepBottom(change){
  const pinned=list.scrollHeight-list.scrollTop-list.clientHeight<32;
  change();
  if(pinned)list.scrollTop=list.scrollHeight;
}
function expandQueue(open,tab){
  open=!!(open&&view?.control);
  keepBottom(()=>{
    if(open)progress.collapse();
    queue.hidden=!open;
    showCalls.setAttribute("aria-expanded",String(open));
    const hasTabs=queue.classList.contains("with-history"),panel=hasTabs?"会话详情":"调用队列";
    showCalls.setAttribute("aria-label",(open?"收起":"展开")+panel);
    showCalls.dataset.tip=open?"收起"+panel:hasTabs?"活动、时间线和调用队列":panel;
    if(hasTabs)journal.drawer(open,tab);
    else if(open)drawQueue();
  });
}
function grip(button,direction,action){
  // A drag that generated a click must still change the drawer only once.
  let start=null,dragged=false;
  button.addEventListener("pointerdown",e=>{
    if(e.button!==0||!e.isPrimary)return;
    start=e.clientY;dragged=false;button.setPointerCapture(e.pointerId);
  });
  button.addEventListener("pointermove",e=>{
    if(start===null||!button.hasPointerCapture(e.pointerId))return;
    if(Math.abs(e.clientY-start)>=8){
      dragged=true;
      if(direction*(e.clientY-start)>0){start=null;expandQueue(direction<0)}
    }
  });
  button.addEventListener("lostpointercapture",()=>{start=null});
  button.addEventListener("click",e=>{if(!dragged||!e.detail)action(e);dragged=false});
}
grip(showCalls,-1,e=>{
  expandQueue(queue.hidden);
  if(!e.detail&&!queue.hidden)queue.querySelector('[role="tab"][aria-selected="true"]')?.focus({preventScroll:true});
});
function collapseQueue(){
  expandQueue(false);
  showCalls.focus({preventScroll:true});
}
grip(el("hide-calls"),1,collapseQueue);
togglePause.addEventListener("click",()=>{
  if(!view?.control||view.id!==id||posting||togglePause.disabled||!canWrite)return;
  sync({op:view.control.paused?"resume":"pause",binding:view.binding,controlVersion:view.control.version});
});
function elapsed(at){
  const delta=Math.max(0,Math.floor(Date.now()/1000)-at);
  return delta<60?delta+" 秒":Math.floor(delta/60)+" 分 "+delta%60+" 秒";
}
function phase(call,paused){
  return {pausing:"正在暂停",suspended:paused?"等待继续":"等待接续",connecting:"正在启动",finishing:"正在收尾",queued:"排队中"}[call.state]||"正在处理";
}
function cancelButton(call){
  if(!canWrite||!call?.canCancel||!view.control.online||!target?.group.ready)return null;
  const session=id,binding=view.binding,controlVersion=view.control.version,callId=call.id;
  const pending=posting==="cancel";
  const button=label("button",pending?"正在取消…":"取消本次","phone-cancel");
  button.type="button";button.disabled=!!posting;
  button.title="仅取消本次调用，已完成的操作不会撤销";
  button.addEventListener("click",()=>{
    const c=view?.control;
    if(!canWrite||posting||!target?.group.ready||id!==session||view?.binding!==binding||
        !c?.online||c.version!==controlVersion||!c.currentCall?.canCancel||c.currentCall.id!==callId)return;
    sync({op:"cancel-call",binding,controlVersion,callId});
  });
  return button;
}
function callItem(call,caption,current=false){
  const item=label("article","","call-entry"),time=label("span",elapsed(call.at),"call-age");
  time.dataset.at=String(call.at);
  time.title=new Date(call.at*1000).toLocaleString("zh-CN",{hour12:false});
  const detail=label("p",call.source+" · "+(call.async?"异步":"同步")+" · 已过 ");
  detail.append(time);
  const cancel=current&&cancelButton(call);
  if(cancel)item.append(cancel);
  item.append(label("strong",caption+"　"+call.summary),detail,label("p",call.selector+"  "+call.id,"call-id"));
  return item;
}
function drawQueue(){
  if(queue.hidden||queueRows.hidden||!view?.control)return;
  const c=view.control,stamp=JSON.stringify([id,c,view.binding,canWrite,posting,target?.group.ready]);
  if(stamp===lastQueue){
    for(const time of queueRows.querySelectorAll(".call-age"))time.textContent=elapsed(+time.dataset.at);
    return;
  }
  lastQueue=stamp;
  const top=queueRows.scrollTop,current=c.currentCall,rows=document.createDocumentFragment();
  if(!current&&!c.waitingCalls.length){
    rows.append(label("p","没有正在处理或排队的调用。","call-empty"));
  }else{
    rows.append(current?callItem(current,phase(current,c.paused),true):label("p","暂无当前调用","call-empty"));
    if(!c.waitingCalls.length)rows.append(label("p","没有排队的调用","call-empty"));
    c.waitingCalls.forEach((call,i)=>rows.append(callItem(call,"排队 "+(i+1))));
  }
  queueRows.replaceChildren(rows);queueRows.scrollTop=top;
}
function sessionControls(){
  const c=isArchived()?null:view?.control;
  strip.hidden=showCalls.disabled=!c;
  if(!c){el("header-waiting").textContent="";progress.clear();expandQueue(false);closePanel();return}
  const call=c.currentCall,state=call?.state,waiting=c.waitingCalls.length,pausing=state==="pausing";
  let text=state==="finishing"?"收尾中":state==="suspended"?"待续":state==="queued"?"排队中":call?"处理中":waiting||c.busy?"排队中":"空闲";
  let color=c.busy?"active":"idle";
  if(!target?.group.ready||!c.online){color="offline";text="离线"}
  else if(pausing){color="active";text="正在暂停"}
  else if(c.paused){color="paused";text="已暂停 · "+(!call&&waiting?"排队 "+waiting:text)}
  const presence=el("presence");
  presence.dataset.state=color;
  if(presence.textContent!==text)presence.textContent=text;
  presence.title=text;
  el("call-count").textContent=String(waiting);
  el("call-count").hidden=!waiting;
  el("header-waiting").textContent=waiting?"排队 "+waiting:"";
  if(!handset)el("room-status").textContent=color==="offline"?"离线":"";
  progress.update();
  togglePause.classList.toggle("resume",c.paused&&!pausing);
  togglePause.disabled=!canWrite||!c.online||!target.group.ready||!!posting||pausing||(!c.supported&&!c.paused);
  const caption=pausing?"正在暂停…":c.paused?"继续":!c.supported?"需升级":"暂停";
  const name=pausing?"正在暂停会话":c.paused?"继续会话":c.supported?"暂停会话":caption;
  if(togglePause.getAttribute("aria-label")!==name){
    togglePause.setAttribute("aria-label",name);
    const icon=actionIcon(pausing?"spinner":c.paused?"play":"pause",pausing?"spinner":"");
    const upgrade=!c.supported&&!c.paused&&!pausing;
    togglePause.classList.toggle("upgrade",upgrade);
    togglePause.replaceChildren(...(handset?[icon,name]:upgrade?[caption]:[icon]));
  }
  togglePause.dataset.tip=!canWrite?"此设备仅可查看会话":color==="offline"?"会话已离线":!c.supported&&!c.paused?"请更新执行电脑上的 Rewire":c.paused?"继续原调用，再按顺序处理队列":"暂停处理，保留当前调用和队列";
  drawQueue();
  syncPanels();
}
const model=el("model"),usage=el("usage"),modelPanel=el("model-panel"),usagePanel=el("usage-panel");
let editor=null;
const executorOf=setting=>setting.executor||"codex";
const executorName=value=>value==="opencode"?"OpenCode":value==="pi"?"Pi":"Codex";
const modelLabel=(kind,id)=>kind==="opencode"?id:id.replace(/^openrouter\//,"");
const shortModel=id=>id.split("/").at(-1);
const publisher=id=>id.includes("/")?id.split("/")[0]:"其他";
function pretty(name){
  if(name==="default")return "默认";
  if(name==="xhigh")return "XHigh";
  if(name.startsWith("gpt-")){
    const [version,...suffix]=name.slice(4).split("-");
    return "GPT-"+version+(suffix.length?" "+pretty(suffix.join("-")):"");
  }
  return name[0].toUpperCase()+name.slice(1);
}
function closePanel(restore=false){
  const focus=!modelPanel.hidden?model:!usagePanel.hidden?usage:null;
  editor=null;
  modelPanel.hidden=usagePanel.hidden=true;
  model.setAttribute("aria-expanded","false");usage.setAttribute("aria-expanded","false");
  if(focus)mobile?.panelChanged();
  if(restore&&focus)focus.focus({preventScroll:true});
}
function placePanel(){
  if(handset)return;
  for(const [panel,button] of [[modelPanel,model],[usagePanel,usage]]){
    if(panel.hidden)continue;
    const anchor=button.getBoundingClientRect(),container=strip.parentElement.getBoundingClientRect();
    panel.style.left=Math.max(0,Math.min(anchor.left-container.left,container.width-panel.offsetWidth))+"px";
    panel.style.maxHeight=Math.max(88,window.innerHeight-container.bottom-16)+"px";
  }
}
function syncPanels(){
  const p=view.execution;
  model.hidden=!p;
  usage.disabled=!view.binding;
  const u=view.contextUsage;
  const ratio=u&&u.window>0?100*u.used/u.window:null;
  const amount=ratio===null?"—":ratio.toFixed(1)+"%";
  const hint="上下文 "+amount+"，查看用量或开启新上下文";
  usage.setAttribute("aria-label",hint);usage.dataset.tip=hint;
  el("percent").textContent=amount;
  el("used-arc").setAttribute("stroke-dasharray",Math.min(100,ratio||0)+" 100");
  usage.classList.toggle("nearly-full",ratio>=90);
  el("usage-hint").textContent=ratio===null?"暂无当前上下文的用量记录":"按最近一次用量估算，单位为 Token";
  el("used-count").textContent=u?u.used.toLocaleString("en-US"):"—";
  el("window-count").textContent=u?u.window.toLocaleString("en-US"):"—";
  if(p){
    const cur=p.current,kind=executorOf(cur),external=kind!=="codex",name=external?shortModel(cur.model):pretty(cur.model),effort=pretty(cur.effort),fast=cur.fast?"开":"关";
    const short=external?name:name.replace(/^GPT-/,"");
    const title=el("model-title");
    title.textContent=short;
    if(external)delete title.dataset.short;
    else title.dataset.short=short.split(" ")[0];
    el("effort").textContent=effort;
    el("fast-divider").hidden=el("fast").hidden=external;
    el("fast").textContent=external?"":"Fast "+fast;
    model.classList.toggle("accelerated",cur.fast);
    model.dataset.tip=external?executorName(kind)+"，模型 "+modelLabel(kind,cur.model)+"，思考强度 "+effort:"Codex，模型 "+name+"，思考强度 "+effort+"，Fast "+fast;
    model.setAttribute("aria-label","会话设置，"+model.dataset.tip);
    model.disabled=!!posting;
  }
  if(editor){
    if(!p||editor.id!==id||editor.binding!==view.binding||editor.profile!==JSON.stringify(p)
        ||editor.writable!==canWrite||editor.ready!==target.group.ready){
      mobile?.close();closePanel();issue="连接或设置已变化，请重新打开模型设置。";
    }else if(editor.busy!==!!(view.control.busy||view.pending)){
      editor.busy=!!(view.control.busy||view.pending);drawModel();
    }
  }
  placePanel();
}
function panelButton(key,text,action){
  const button=label("button",text);
  button.type="button";button.id=key;
  button.addEventListener("click",action);
  return button;
}
function drawModel(focus){
  const {draft:d,page}=editor,p=view.execution;
  const editable=canWrite&&target.group.ready&&p.options.length>0;
  const kind=executorOf(d),external=kind!=="codex",switching=kind!==executorOf(p.current);
  const options=p.options.filter(o=>executorOf(o)===kind);
  const selected=options.find(item=>item.id===d.model);
  const grouped=external&&!handset;
  const valid=selected?.efforts.includes(d.effort)&&(!d.fast||selected.fast)&&!(switching&&editor.busy);
  const body=document.createDocumentFragment();
  const focused=focus||document.activeElement?.id;
  function go(page,key){editor.page=page;drawModel(key)}
  if(page!=="overview"){
    const models=page==="models",executors=page==="executors",vendors=page==="publishers";
    const caption=executors?"执行器":vendors?"厂商":models?"模型":"思考强度";
    const back=panelButton("back-options",caption,()=>{
      if(models&&grouped)go("publishers","back-options");
      else go("overview",vendors?"models":page);
    });
    back.prepend(actionIcon("chevron-left"));body.append(back);
    const items=label("div","","option-list");
    const choices=executors?[...new Set(p.options.map(executorOf))]:
      vendors?[...new Set(options.map(o=>publisher(o.id)))].sort():models?options.map(o=>o.id):selected?.efforts||[];
    const render=query=>{
      const nodes=[];
      choices.forEach((choice,i)=>{
        if(models&&grouped&&publisher(choice)!==editor.publisher)return;
        const title=executors?executorName(choice):vendors?(choice==="openrouter"&&kind==="pi"?"路由":pretty(choice)):
          external&&models?(grouped?(kind==="opencode"?choice.slice(choice.indexOf("/")+1):shortModel(choice)):modelLabel(kind,choice)):pretty(choice);
        if(query&&!choice.toLowerCase().includes(query)&&!title.toLowerCase().includes(query))return;
        const button=panelButton("option-"+i,title,()=>{
          if(vendors){editor.publisher=choice;return go("models","back-options")}
          if(executors&&choice!==kind){
            if(editor.busy)return;
            editor.draft=choice===executorOf(p.current)?{...p.current}:
              {...(choice!=="codex"?{executor:choice}:{}),model:"",effort:choice==="opencode"?"default":"high",fast:false};
            if(!editor.draft.model)return go(choice!=="codex"&&!handset?"publishers":"models","back-options");
          }else if(models){
            const option=options[i];
            d.model=option.id;
            if(!option.efforts.includes(d.effort))d.effort=option.efforts.includes("high")?"high":option.efforts[0];
            if(!option.fast)d.fast=false;
          }else if(!executors)d.effort=choice;
          go("overview",page);
        });
        const checked=choice===(executors?kind:vendors?d.model&&publisher(d.model):models?d.model:d.effort);
        button.disabled=executors&&editor.busy&&!checked;
        button.setAttribute("aria-pressed",String(checked));
        if(checked)button.append(actionIcon("check"));
        nodes.push(button);
      });
      items.replaceChildren(...(nodes.length?nodes:[label("p",vendors?"没有匹配的厂商":"没有匹配的模型","option-note")]));
      items.scrollTop=0;
    };
    if(external&&(models||vendors)){
      const search=document.createElement("input");
      search.type="search";search.id="model-search";search.placeholder=vendors?"搜索厂商":grouped?"搜索模型":"搜索模型或厂商";
      search.setAttribute("aria-label",search.placeholder);
      search.addEventListener("input",()=>render(search.value.trim().toLowerCase()));
      body.append(search);
    }
    render("");body.append(items);
  }else{
    const hasChoice=p.options.some(o=>executorOf(o)!==kind);
    const rows=[["executors","executor","执行器",executorName(kind)],
      ["models","model","模型",d.model?(external?modelLabel(kind,d.model):pretty(d.model)):"请选择模型"],
      ["efforts","effort","思考强度",selected?pretty(d.effort):"—"]];
    for(const [key,glyph,caption,value] of rows){
      const button=panelButton(key,caption,()=>go(grouped&&key==="models"?"publishers":key,"back-options"));
      button.prepend(actionIcon(glyph));
      button.append(label("span",value),actionIcon("chevron-right","next"));
      button.title=value;
      button.disabled=!editable||(key==="efforts"&&!selected)||(key==="executors"&&(editor.busy||!hasChoice));
      body.append(button);
    }
    if(!external){
      const fast=panelButton("switch-fast","Fast",()=>{d.fast=!d.fast;drawModel()});
      fast.setAttribute("role","switch");fast.setAttribute("aria-checked",String(d.fast));
      fast.disabled=!editable||!selected?.fast;
      fast.prepend(actionIcon("fast"));fast.append(label("span",d.fast?"开":"关"),label("i","","switch"));
      fast.dataset.tip=editable&&!selected?.fast?"当前模型不支持 Fast":"回复更快，用量更高";
      body.append(fast);
    }
    const busyHint=hasChoice?"空闲后可切换执行器，设置下轮生效":"模型设置将在下次调用时生效";
    const note=!target.group.ready?"代理离线，暂时无法修改":!canWrite?"此设备仅可查看模型设置":
      !p.options.length?"当前电脑未提供可选模型，请检查代理版本或连接。":editor.busy?busyHint:
      !valid&&d.model?"当前配置不可用，请重新选择。":"";
    if(note)body.append(label("p",note,"option-note"));
    const actions=label("div","","panel-actions");
    if(editable){
      const reset=panelButton("reset-options","恢复默认",()=>{
        editor.draft={model:"gpt-6.3-astra",effort:"high",fast:false};drawModel();
      });
      reset.disabled=editor.busy&&executorOf(p.current)!=="codex";
      reset.prepend(actionIcon("reset"));if(p.options.some(o=>executorOf(o)==="codex"&&o.id==="gpt-6.3-astra"&&o.efforts.includes("high")))actions.append(reset);
    }
    actions.append(panelButton("cancel-options",editable?"取消":"关闭",()=>closePanel(true)));
    if(editable){
      const save=panelButton("save-options",switching?"切换":"保存",()=>{
        if(posting||!editor||editor.id!==id||view?.binding!==editor.binding||!canWrite||!valid)return;
        closePanel(true);
        if(switching||Object.keys(d).some(k=>p.current[k]!==d[k]))sync({op:"configure",binding:view.binding,serial:p.serial,settings:d});
      });
      save.disabled=!valid;
      actions.append(save);
    }
    body.append(actions);
  }
  modelPanel.replaceChildren(body);placePanel();
  if(handset){
    mobile.panelChanged();
    if(focused==="back-options")el("sheet-title").focus({preventScroll:true});
  }
  const next=focused&&el(focused);
  if(next&&modelPanel.contains(next))next.focus({preventScroll:true});
}
function openPanel(button,panel){
  const open=panel.hidden;
  closePanel();
  if(!open||button.disabled||button.hidden||!view?.binding)return;
  panel.hidden=false;button.setAttribute("aria-expanded","true");
  mobile?.showInfo();
  if(button===model){
    const p=view.execution;
    editor={id,binding:view.binding,profile:JSON.stringify(p),draft:{...p.current},page:"overview",
      writable:canWrite,ready:target.group.ready,busy:!!(view.control.busy||view.pending)};
    drawModel();
  }
  placePanel();panel.focus({preventScroll:true});
}
model.addEventListener("click",()=>openPanel(model,modelPanel));
usage.addEventListener("click",()=>openPanel(usage,usagePanel));
function controls(){keepBottom(updateControls)}
function sendIndicator(sending){
  const icon=send.querySelector("svg");
  icon.classList.toggle("spinner",sending);
  icon.querySelector("use").setAttribute("href",sending?"#rw-spinner":"#rw-send");
  send.setAttribute("aria-busy",String(sending));
  send.setAttribute("aria-label",sending?"发送中":"发送");
}
function updateControls(){
  journal.update();
  const archived=isArchived();
  room.classList.toggle("archived",archived);
  el("archive-bar").hidden=!archived;
  restore.hidden=!archived||!movable(target.entry);
  restore.disabled=!!posting;
  el("archive-undo").disabled=!canWrite||!!posting;
  sessionControls();
  sendIndicator(posting===true);
  editSession.disabled=menuAppearance.disabled=!editable();
  editSession.hidden=!handset&&(!view||!canWrite||archived);
  if(appearance.open)checkAppearance();
  grouping.validate();
  const active=canWrite&&!archived&&view?.id===id&&target?.group.ready;
  const enabled=available();
  start.disabled=!enabled;
  start.dataset.tip=canWrite===false?"此设备仅可查看会话":enabled?"保留聊天记录，从下一条消息开始使用新上下文"
    :posting||view?.pending?"请等待当前任务结束":!active?"请先选择可用的会话"
    :!view.stored?"请等待聊天记录保存":"当前已是新上下文";
  const empty=!input.value.trim()&&!media.hasParts();
  send.dataset.tip=posting===true?"":canWrite===false?"此设备仅可查看会话":!active?"会话上线后可发送":posting?"正在提交请求":view?.control?.busy||view?.control?.paused?"发送并排队"
    :empty?"输入消息后即可发送":handset?"发送":"发送  Enter · Shift + Enter 换行";
  if(confirmation&&!current(confirmation)){
    dismiss();issue="会话状态已变化，请核对后再开启新上下文。";
  }
  input.disabled=!canWrite||archived||view?.id!==id||!!posting;
  const queued=view?.control?.paused||view?.control?.busy||view?.control?.waitingCalls.length;
  input.placeholder=handset&&queued?"输入消息，发送后排队":view?.control?.paused?"会话已暂停，发送后将排队":view?.control?.busy?"输入下一条消息，发送后排队":"输入消息…";
  send.disabled=!active||posting||(!view?.control&&!!view?.pending)||empty||input.value.length>8000;
  note.textContent=canWrite===false?"此设备仅可查看":posting==="new-context"?"正在开启新上下文…":posting==="appearance"?"正在保存名称和图标…":posting==="control"?"正在更新…":posting==="configure"?"正在保存模型设置…":posting==="create"?"正在创建会话…":posting?"":!view?(id?"等待会话连接":"选定会话后即可发送"):!active?"重新上线后可发送":
    input.value.length>7500?input.value.length+" / 8000":handset&&view.control?.paused?"会话已暂停":"";
  warn.textContent=issue||(view?.stored===false?"记录暂未写入磁盘，重启服务后可能丢失。":"");
  warn.hidden=!warn.textContent;
  if(!warn.hidden)warn.prepend(actionIcon("warn","warning-icon"));
  media.update();
  hostPage.update();
  mobile?.update();
}
function welcome(title,body,help=false){
  el("welcome-title").textContent=title;
  el("welcome-note").textContent=body;
  el("connect-help").hidden=!help;
  el("welcome").hidden=list.childElementCount>0;
}
// The bundled lexer is local. Only build known elements, never insert model HTML.
/* @MARKED@ */
const proseTags=new Map([["paragraph","p"],["strong","strong"],["em","em"],["del","del"],
  ["blockquote","blockquote"],["br","br"],["hr","hr"]]);
function proseText(text){
  // Decode individual Markdown character references, never whole tags or fragments.
  return text.replace(/&(?:#[0-9]{1,7}|#[xX][0-9a-fA-F]{1,6}|[a-zA-Z][a-zA-Z0-9]{1,31});/g,
    entity=>new DOMParser().parseFromString(entity,"text/html").body.textContent);
}
function appendMarkdown(parent,tokens,files){
  const add=(p,name)=>p.appendChild(document.createElement(name));
  for(const t of tokens){
    const tag=proseTags.get(t.type);
    if(tag){
      const node=add(parent,tag);
      if(t.tokens)appendMarkdown(node,t.tokens,files);
      continue;
    }
    switch(t.type){
      case "space":break;
      case "heading":appendMarkdown(add(parent,"h"+t.depth),t.tokens,files);break;
      case "text":
        if(t.tokens)appendMarkdown(parent,t.tokens,files);
        else parent.append(proseText(t.text));
        break;
      case "escape":parent.append(t.text);break;
      case "codespan":add(parent,"code").textContent=t.text;break;
      case "code":{
        const code=add(add(parent,"pre"),"code");
        code.textContent=t.text;
        if(t.lang)code.dataset.language=t.lang.split(/\s+/)[0];
        break;
      }
      case "link":
      case "image":{
        const file=files?.find(f=>t.href==="rewire://asset/"+f.id&&/^[a-f0-9-]{36}$/.test(f.id));
        if(file){
          parent.append(media.replyResource(file,t.type==="image",t.text));
          break;
        }
        // All other images remain text or explicit web links.
        let url;
        try{url=new URL(proseText(t.href));}catch{}
        let link=parent;
        if(url && /^https?:\/\//i.test(t.href) && !/[\s\\\x00-\x1f]/.test(t.href)){
          link=add(parent,"a");
          link.href=url.href;
          link.target="_blank";
          link.rel="noopener noreferrer";
          link.title=url.href;
        }
        if(t.type==="image")link.append(t.text||"图片");
        else appendMarkdown(link,t.tokens);
        break;
      }
      case "list":{
        const list=add(parent,t.ordered?"ol":"ul");
        if(t.ordered)list.start=t.start;
        for(const item of t.items){
          const li=add(list,"li");
          if(item.task){
            li.className="task";
            const box=add(li,"input");
            box.type="checkbox";
            box.disabled=true;
            box.checked=item.checked;
            box.setAttribute("aria-label",box.checked?"已完成":"未完成");
          }
          appendMarkdown(li,item.tokens,files);
        }
        break;
      }
      case "table":{
        const frame=add(parent,"div");
        frame.className="table-wrap";
        const table=add(frame,"table");
        function row(group,cells,tag){
          const tr=add(group,"tr");
          cells.forEach((cell,i)=>{
            const td=add(tr,tag);
            if(tag==="th")td.scope="col";
            if(t.align[i])td.className=t.align[i];
            appendMarkdown(td,cell.tokens,files);
          });
        }
        row(add(table,"thead"),t.header,"th");
        const body=add(table,"tbody");
        for(const cells of t.rows)row(body,cells,"td");
        break;
      }
      default:parent.append(t.raw); // Raw HTML and unsupported syntax are visible as text.
    }
  }
}
function replyBody(source,files){
  const body=document.createElement("div");
  body.className="reply-md";
  try{
    appendMarkdown(body,marked.lexer(source,{gfm:true,breaks:true}),files);
  }catch{
    body.textContent=source;
    body.className=""; // Preserve the complete literal answer on a parser failure.
  }
  return body;
}
// Mixed desktop messages retain the composer sequence. Never use the
// legacy question fallback, transcript or correction when parts are present.
function duration(seconds,roundUp=true){
  const t=roundUp?Math.ceil(seconds):Math.floor(seconds);
  const pad=n=>String(n).padStart(2,"0");
  return (t>=3600?pad(Math.floor(t/3600))+":":"")+pad(Math.floor(t/60)%60)+":"+pad(t%60);
}
const fileIconsByName=new Map(),fileIconsByExtension=new Map();
for(const icon of document.querySelectorAll('symbol[id^="file-icon-"]')){
  const {filenames,extensions}=icon.dataset;
  if(filenames)for(const name of filenames.split(" "))fileIconsByName.set(name,icon.id);
  if(extensions)for(const ext of extensions.split(" "))fileIconsByExtension.set(ext,icon.id);
}
function fileTypeIcon(name,cls="sent-icon"){
  // Match package.json before .json and the longest suffix (.d.ts) before .ts.
  const lower=name.toLowerCase();
  let id=fileIconsByName.get(lower);
  for(let dot=lower.indexOf(".");!id&&dot!==-1;dot=lower.indexOf(".",dot+1)){
    id=fileIconsByExtension.get(lower.slice(dot+1));
  }
  return svgIcon(id||"rw-file",cls);
}
function sentParts(parent,parts,bind,editable=false){
  for(const p of parts){
    if(p.kind==="text"){parent.append(p.text);continue}
    const chip=document.createElement("span");
    chip.className="sent-part";
    chip.dataset.kind=p.kind;
    let icon,caption;
    if(p.kind==="voice"){
      const t=Math.ceil(p.millis/1000);
      const clock=Number.isFinite(t)&&t>0?duration(t):"";
      caption=clock?"语音 "+clock:"语音";
      icon=actionIcon("mic","sent-icon");
    }else if(p.kind==="file"){
      const name=String(p.name||"附件"),chars=Array.from(name);
      icon=fileTypeIcon(name);
      caption=chars.length>27?chars.slice(0,17).join("")+"…"+chars.slice(-8).join(""):name;
      chip.title=name;
    }else continue;
    const title=document.createElement("bdi");
    title.textContent=caption;
    chip.append(icon,title);
    bind?.(chip,p,editable);
    parent.append(chip);
  }
}
function bubble(author,body,kind,ts,parts,bind,files){
  const block=document.createElement("div"),by=document.createElement("div");
  block.className="bubble "+kind;by.className="byline";
  by.textContent=author;
  const content=kind?document.createElement("p"):replyBody(body,files);
  if(kind==="mine"&&Array.isArray(parts)&&parts.length)sentParts(content,parts,bind);
  else if(kind)content.textContent=body;
  if(kind==="failed")content.prepend(actionIcon("warn","warning-icon"));
  block.append(by,content);
  // A legacy reply may have no clock. Never substitute the question or refresh time.
  if(Number.isSafeInteger(ts)&&ts>0&&ts<=253402300799){
    const time=document.createElement("time"),date=new Date(ts*1000);
    const pad=n=>String(n).padStart(2,"0");
    time.dateTime=date.toISOString();
    time.textContent=date.getFullYear()+"-"+pad(date.getMonth()+1)+"-"+pad(date.getDate())+" "+pad(date.getHours())+":"+pad(date.getMinutes());
    block.append(time);
  }
  return block;
}
// A foreground Web/phone reader acknowledges only the answers actually on screen.
// Rendering, an open picker, an obscured tab or revisiting a question alone do not count.
const readAccount=document.body.dataset.webUser;
const readHere=new Set(),onScreen=new Set(),waitingRead=new Set();
let readTimer,postingRead=false;
function scheduleReads(){
  clearTimeout(readTimer);
  if(readAccount&&document.visibilityState==="visible"&&document.hasFocus())
    readTimer=setTimeout(collectReads,450);
}
function collectReads(){
  if(document.visibilityState!=="visible"||!document.hasFocus()||overview?.opened())return;
  const box=list.getBoundingClientRect();
  for(const answer of onScreen){
    const call=answer.dataset.result;
    if(!call||readHere.has(call))continue;
    const rect=answer.getBoundingClientRect(),top=Math.max(rect.top,box.top,0);
    const height=Math.min(rect.bottom,box.bottom,innerHeight)-top;
    if(height<=0||height<Math.min(rect.height,box.height,innerHeight)/2)continue;
    const hit=document.elementFromPoint(rect.left+rect.width/2,top+height/2);
    if(hit&&answer.contains(hit))waitingRead.add(call);
  }
  postReads();
}
async function postReads(){
  if(postingRead||!waitingRead.size)return;
  postingRead=true;
  const seen=Array.from(waitingRead).slice(0,20);
  try{
    const response=await fetch("/",{method:"POST",credentials:"same-origin",
      headers:{"Content-Type":"application/json","X-Rewire":"web-account"},
      body:JSON.stringify({op:"overview",account:readAccount,seen,ackOnly:true})});
    if(response.status===204){
      for(const call of seen){readHere.add(call);waitingRead.delete(call)}
      if(overview)drawPicker();
    }else if(response.status<500){waitingRead.clear()}
  }catch{}finally{
    postingRead=false;
    if(waitingRead.size)setTimeout(postReads,waitingRead.has(seen[0])?5000:100);
  }
}
const readObserver=readAccount&&typeof IntersectionObserver!=="undefined"?
  new IntersectionObserver(entries=>{
    for(const e of entries){
      if(e.isIntersecting&&e.target.isConnected)onScreen.add(e.target);
      else onScreen.delete(e.target);
    }
    scheduleReads();
  },{root:list}):null;
if(readObserver){
  window.addEventListener("focus",scheduleReads);
  document.addEventListener("visibilitychange",scheduleReads);
  list.addEventListener("scroll",scheduleReads,{passive:true});
  window.addEventListener("resize",scheduleReads);
  document.addEventListener("click",scheduleReads);
  document.addEventListener("keyup",scheduleReads);
}
function render(turns,force){
  readObserver?.disconnect();onScreen.clear();
  const wasNearEnd=force||list.scrollHeight-list.scrollTop-list.clientHeight<95;
  const oldTop=list.scrollTop;
  const rows=document.createDocumentFragment();
  media.resetPreviews?.();
  const boundary=turns.reduce((n,t,i)=>t.contextAfter?i:n,-1);
  for(const [index,t] of turns.entries()){
    const mine=bubble("你",t.question,"mine",t.at,t.parts,media.bind);
    media.retry(mine,t,!isArchived()&&index>boundary);
    rows.append(mine);
    if(t.state==="cancelled"){
      const time=mine.querySelector("time")||mine.appendChild(label("span","","cancel-info"));
      time.append(label("span","已取消","cancelled"));
    }else if(["completed","failed"].includes(t.state)){
      const reply=bubble("Rewire",t.answer||"没有收到文字回复。",t.state==="completed"?"":"failed",t.answeredAt,null,null,t.replyFiles);
      rows.append(reply);
      if(readObserver&&t.id&&!readHere.has(t.id)){
        reply.dataset.result=t.id;
        readObserver.observe(reply);
      }
    }
    if(t.contextAfter===true)rows.append(label("div","新上下文从这里开始","context-after"));
  }
  list.replaceChildren(rows);
  el("welcome").hidden=!!turns.length;
  list.scrollTop=wasNearEnd?list.scrollHeight:oldTop;
}
function size(){
  if(!input.getClientRects().length)return;
  const atEnd=list.scrollHeight-list.scrollTop-list.clientHeight<32;
  input.style.height="auto";
  input.style.height=input.scrollHeight+"px"; // The shared composer maximum is enforced by CSS.
  if(atEnd)list.scrollTop=list.scrollHeight;
}

function label(tag,text,cls){
  const part=document.createElement(tag);
  part.textContent=text;
  if(cls)part.className=cls;
  return part;
}
// Match the desktop picker. Labels can repeat. Only the session id selects a target.
function hostId(group){return group?.sessions.find(item=>item.main)?.id}
function agentTag(group){
  if(group.local&&!phone)return "本机";
  const others=groups.filter(g=>g!==group&&g.agent===group.agent);
  if(!others.length)return "";
  const id=hostId(group);
  let n=4;
  while(n<id.length&&others.some(g=>(phone||!g.local)&&hostId(g).endsWith(id.slice(-n))))n++;
  return id.slice(-n);
}
function agentTitle(group){
  const tag=agentTag(group);
  return tag?group.agent+" · "+tag:group.agent;
}
function headerAgent(group){
  const unique=!groups.some(g=>g!==group&&g.agent===group.agent);
  return !handset&&unique?group.agent:agentTitle(group);
}
/* @SESSION_GROUPS@ */
/* @SESSION_OVERVIEW@ */
/* @SHARED_FILES@ */
/* @FILE_VIEWER@ */
/* @PROJECTS@ */
const projects=createProjects();
const grouping=createSessionGroups();
const overview=!phone&&readAccount?createSessionOverview():null;
if(overview)mountSharedFiles();
// Fold the whole host, preserving all nested project and folder choices.
const foldedHosts=new Set(),hostFoldsKey="rewire.collapsedHosts.v1";
try{
  const ids=JSON.parse(localStorage.getItem(hostFoldsKey));
  if(Array.isArray(ids))for(const key of ids)if(typeof key==="string")foldedHosts.add(key);
}catch{}
function setHostFold(owner,folded){
  if(folded)foldedHosts.add(owner);else foldedHosts.delete(owner);
  try{localStorage.setItem(hostFoldsKey,JSON.stringify([...foldedHosts]))}catch{}
}
function hostDisclosure(block,owner,name){
  const button=label("button","","host-fold");
  button.type="button";button.dataset.foldHost=owner;
  button.append(actionIcon("chevron-down","host-chevron"));
  function update(){
    const folded=foldedHosts.has(owner);
    block.classList.toggle("host-folded",folded);
    button.setAttribute("aria-expanded",String(!folded));
    button.dataset.tip=(folded?"展开":"收起")+"主机 · "+name;
    button.setAttribute("aria-label",button.dataset.tip);
  }
  button.addEventListener("click",()=>{
    setHostFold(owner,!foldedHosts.has(owner));
    update();
  });
  update();
  return button;
}
function drawPicker(){
  // Preserve the native drag source across status-only poll responses.
  if(grouping.dragging())return;
  const stamp=JSON.stringify([groups,id,canWrite,inArchive,!!direct?.active(),overview?.update()]);
  if(stamp===signature)return;
  signature=stamp;
  projects.reconcile();
  const focused=document.activeElement?.dataset;
  // A different session can start or finish while the phone sheet is open.
  // Never carry a pending choice across a change to the selected row's bindings.
  if(handset&&menuEntry){
    const {entry:next,group}=find(menuEntry.id)||{};
    if(!hasActions(next,group)||menuOutline!==group?.outline?.binding||next.pinBinding!==menuEntry.pinBinding||
        next.archiveBinding!==menuEntry.archiveBinding||next.name!==menuEntry.name)hideActions();
    else updateArchiveAction(next);
  }else hideActions();
  const top=picker.scrollTop,frag=document.createDocumentFragment();
  const count=groups.reduce((n,g)=>n+(g.archivedSessions?.length||0),0);
  archiveNavigation();
  archiveOpen.querySelector("span").textContent=archiveBack.querySelector("span").textContent=count?String(count):"";
  el("agent-count").textContent=(inArchive?count:groups.reduce((n,g)=>n+g.sessions.length,0))+" 个会话";
  if(!groups.length)frag.append(label("p","暂无会话。连接第一台电脑后会自动显示。","directory-note"));
  else if(inArchive&&!count)frag.append(label("p","暂无已归档的会话","directory-note"));
  for(const group of groups){
    // A legacy directory has no outline. Keep its pin-first order.
    const entries=inArchive?[...(group.archivedSessions||[])].sort((a,b)=>b.archivedAt-a.archivedAt)
      :phone&&!group.outline?[...group.sessions].sort((a,b)=>(b.pinOrder||0)-(a.pinOrder||0)):group.sessions;
    if(!entries.length)continue;
    const block=document.createElement("div"),by=document.createElement("div");
    block.className="agent-block";block.setAttribute("role","group");
    const tag=agentTag(group),name=agentTitle(group);
    block.setAttribute("aria-label","代理 "+name);
    by.className="node-label"+(group.ready?"":" wait");
    by.dataset.tip="代理 "+name;
    const owner=hostId(group);
    block.dataset.machine=owner;
    // Keep the menu accessible when folded. The archive heading remains a direct link.
    const fold=!inArchive&&owner?hostDisclosure(block,owner,name):null;
    const heading=fold||(owner?label("button","","host-link"):by);
    heading.append(actionIcon(group.local&&!phone?"monitor":"laptop"),label("span",group.agent,"node-name"));
    if(tag)heading.append(label("small",tag,fold&&group.local?"local-tag":""));
    if(fold){
      overview?.branch(fold,owner,"");
      by.append(fold,grouping.moreButton(group));
    }
    else if(owner){
      heading.type="button";heading.dataset.host=owner;
      heading.setAttribute("aria-label","查看主机状态 · "+name);
      heading.setAttribute("aria-controls","host-dialog");
      if(handset){
        heading.setAttribute("aria-haspopup","dialog");
        heading.append(actionIcon("chevron-right"));
      }
      by.append(heading);
    }

    block.append(by);
    // Shortcuts never take a row out of its shared group or affect its sort order.
    if(phone&&!inArchive&&group.outline){
      const pins=entries.filter(s=>s.pinOrder>0).sort((a,b)=>b.pinOrder-a.pinOrder);
      if(pins.length){
        const shortcuts=label("div","","phone-pins");
        shortcuts.setAttribute("role","group");shortcuts.setAttribute("aria-label","置顶会话");
        for(const item of pins){
          const link=label("button","");
          link.type="button";link.dataset.shortcut=item.id;
          link.append(svgIcon("session-icon-pin"),label("span",item.name,"pick-name"));
          link.setAttribute("aria-label","打开置顶会话 · "+item.name);
          shortcuts.append(link);
        }
        block.append(shortcuts);
      }
    }
    function sessionRow(item,container,depth=0){
      const button=document.createElement("button");
      button.type="button";button.className="session-item";button.dataset.session=item.id;
      if(depth)button.style.setProperty("--level",depth);
      if(grouping.canDrag(item,group))grouping.draggable(button);
      const pinned=phone&&!inArchive&&item.pinOrder>0;
      button.dataset.tip=name+" / "+item.name+(pinned?" · 已置顶":"");
      const status=[item.online===false?"离线":"",item.paused?"暂停":!item.waiting&&(item.busy||item.pending)?"忙":"",item.waiting?"排队 "+item.waiting:""].filter(Boolean).join(" · ");
      const hasDraft=item.id!==id&&!!(drafts.get(item.id)?.parts||drafts.get(item.id)?.value.trim());
      button.setAttribute("aria-label",button.dataset.tip+(hasDraft?"，有草稿":"")+"，"+(status||"空闲"));
      if(item.id===id&&!direct?.active())button.setAttribute("aria-current","true");
      button.append(sessionIcon(item.icon),label("span",item.name,"pick-name"));
      if(pinned)button.append(svgIcon("session-icon-pin","pin-mark"));
      if(hasDraft)button.append(label("small","草稿","draft-flag"));
      if(item.paused||!group.ready||item.online===false||item.waiting){
        const tag=item.paused?"暂停":!group.ready||item.online===false?"离线":"排队";
        button.append(label("small",tag+(item.waiting?" "+item.waiting:"")));
      }else if(!overview&&(item.busy||item.pending))button.append(actionIcon("spinner","spinner"));
      if(!inArchive)overview?.decorate(button,item.id);
      if(hasActions(item,group)){
        const row=label("div","","session-row"+(item.id===id&&!direct?.active()?" selected":""));
        const more=label("button","","session-more");
        more.type="button";more.dataset.actions=item.id;
        more.setAttribute("aria-label",item.name+" 的更多操作");
        more.setAttribute("aria-haspopup",handset?"dialog":"menu");
        more.setAttribute("aria-controls",handset?"session-actions":"archive-menu");
        more.setAttribute("aria-expanded",String(menuEntry?.id===item.id));
        more.dataset.tip="更多操作";
        row.append(button,more);container.append(row);
      }else container.append(button);
    }
    if(!inArchive&&group.outline)grouping.draw(group,block,sessionRow);
    else for(const item of entries)sessionRow(item,block);
    if(canWrite&&!inArchive&&!group.outline?.projectGroups)projects.draw(group,block);
    frag.append(block);
  }
  picker.replaceChildren(frag);picker.scrollTop=top;
  grouping.restoreMenu();
  const old=[...picker.querySelectorAll("button")].find(row=>focused?.actions?row.dataset.actions===focused.actions:focused?.session?row.dataset.session===focused.session:
    focused?.folder?row.dataset.folder===focused.folder:focused?.manage?row.dataset.manage===focused.manage:
    focused?.branch?row.dataset.branch===focused.branch:
    focused?.preview?row.dataset.preview===focused.preview:
    focused?.foldHost?row.dataset.foldHost===focused.foldHost:
    focused?.owner?row.dataset.owner===focused.owner:focused?.host&&row.dataset.host===focused.host);
  if(old)old.focus({preventScroll:true});
  if(pickerAction&&(groups.length||direct))positionList();
}
function positionList(){
  if(showChats){
    pickerAction=null;
    el("chats-tab").focus({preventScroll:true});return;
  }
  let item=direct?.focusTarget()||picker.querySelector(".group-head.has-current .group-toggle")||
    picker.querySelector("[aria-current]")||picker.querySelector("button[data-session]");
  item=picker.querySelector(".node-label [aria-current]")||item?.closest(".host-folded")?.querySelector(".host-fold")||
    item||direct?.section.querySelector("button");
  if(item&&item.offsetWidth){
    // After a tap, leave focus on the sheet title. WebKit can draw a keyboard ring on a focused row.
    if(pickerAction==="focus")item.focus({preventScroll:true});
    pickerAction=null;
    item.scrollIntoView({block:"nearest"});
  }
}
const rail=el("rail-width");
function toggle(open,event){
  overview?.close();
  hideActions();hideAppMenu();grouping.hideMenu();
  mobile?.close();closePanel();
  pickerAction=open?(handset&&event?.detail>0?"scroll":"focus"):null;
  if(handset){
    opener.setAttribute("aria-expanded",String(open));
    // Feedback and Undo must stay in the active modal's focus scope.
    if(open){
      phonePicker.append(archiveNotice);
      phonePicker.showModal();
    }else if(phonePicker.open){
      phonePicker.close();
      room.append(archiveNotice);
    }
  }else{
    const full=narrow.matches;
    room.classList.toggle("choosing",open&&full);
    progress.update();
    if(open&&!full)room.classList.remove("collapsed");
    const visible=full?open:!room.classList.contains("collapsed");
    opener.setAttribute("aria-expanded",String(visible));
    const glyph=visible?"#rw-collapse-sidebar":"#rw-expand-sidebar";
    opener.querySelector("use").setAttribute("href",glyph);
    opener.dataset.tip=full?"切换会话":visible?"收起侧边栏":"展开侧边栏";
    opener.setAttribute("aria-label",opener.dataset.tip);
    layout();
  }
  if(open)positionList();
}
function toggleRail(event){
  if(singleColumn())toggle(opener.getAttribute("aria-expanded")!=="true",event);
  else{room.classList.toggle("collapsed");toggle(false)}
}
opener.addEventListener("click",toggleRail);
el("connect-help").addEventListener("click",event=>toggle(true,event));
function closePicker(){
  toggle(false);opener.focus({preventScroll:true});
}
el("picker-close").addEventListener("click",closePicker);
room.addEventListener("keydown",e=>{
  if(e.target.closest("#dm-dialog"))return;
  if(e.key==="Escape"&&!el("group-menu").hidden){e.preventDefault();grouping.hideMenu(true);return}
  if(e.key==="Escape"&&el("file-viewer").open&&!e.target.closest("dialog:not(#file-viewer)")){
    e.preventDefault();projects.preview.close(true);return;
  }
  if(document.querySelector(".picture-viewer[open]")||appearance.open||dialog.open||el("group-dialog").open||el("project-dialog").open||e.key!=="Escape")return;
  if(!appMenu.hidden){e.preventDefault();hideAppMenu(true);return}
  if(menuEntry){e.preventDefault();hideActions(true);return}
  if(inArchive&&!showChats&&e.target.closest("#picker,#phone-home,#phone-picker")){e.preventDefault();showArchive(false);return}
  if(handset&&el("host-dialog").open)return;
  if(phonePicker.open){e.preventDefault();closePicker();return}
  if(mobile?.isOpen()){e.preventDefault();mobile.close();return}
  if(!usagePanel.hidden||!modelPanel.hidden)closePanel(true);
  else if(room.classList.contains("choosing"))closePicker();
  else if(el("host-dialog").open){e.preventDefault();hostPage.close()}
  else if(!queue.hidden)collapseQueue();
  else progress.collapse();
});
function outside(e){
  if(!handset&&!e.target.closest('#group-menu,[aria-controls="group-menu"]'))grouping.hideMenu();
  if(!e.target.closest("#app-menu,#app-more"))hideAppMenu();
  if(!handset&&!e.target.closest("#archive-menu,.session-more"))hideActions();
  if(mobile?.isOpen())return;
  if(!e.target.closest("#model,#usage,#model-panel,#usage-panel"))closePanel();
}
document.addEventListener("pointerdown",outside);
document.addEventListener("focusin",outside);
const widthKey="rewire.sidebar.width.v1";
let preferred=200,drag=null;
try{const w=Number(localStorage.getItem(widthKey));if(w>=168&&w<=480)preferred=w}catch{}
function layout(requested=preferred){
  const max=Math.max(168,Math.min(480,room.clientWidth-496));
  const value=Math.max(168,Math.min(max,Math.round(requested)));
  rail.setAttribute("aria-valuemax",String(max));
  rail.setAttribute("aria-valuenow",String(value));
  keepBottom(()=>{room.style.setProperty("--rail-width",value+"px");size();progress.fit()});
  placePanel();
  return value;
}
function storeWidth(value){
  preferred=layout(value);
  try{localStorage.setItem(widthKey,String(preferred))}catch{}
}
rail.addEventListener("pointerdown",e=>{
  if(e.button||!e.isPrimary)return;
  drag={pointer:e.pointerId,x:e.clientX,width:Number(rail.getAttribute("aria-valuenow"))};
  rail.setPointerCapture(e.pointerId);
  room.classList.add("resizing");
});
rail.addEventListener("pointermove",e=>{if(drag?.pointer===e.pointerId)layout(drag.width+e.clientX-drag.x)});
rail.addEventListener("pointerup",e=>{
  if(drag?.pointer===e.pointerId&&e.clientX!==drag.x)storeWidth(drag.width+e.clientX-drag.x);
});
rail.addEventListener("lostpointercapture",()=>{drag=null;room.classList.remove("resizing");layout()});
rail.addEventListener("dblclick",()=>storeWidth(200));
rail.addEventListener("keydown",e=>{
  const w=Number(rail.getAttribute("aria-valuenow"));
  const next={ArrowLeft:w-8,ArrowRight:w+8,Home:168,End:480,Enter:200}[e.key];
  if(next!==undefined){e.preventDefault();storeWidth(next)}
});
if(!handset)narrow.addEventListener("change",()=>toggle(false));
window.addEventListener("resize",()=>layout());
function choose(key,close=true,viaOverview=false){
  if(close)projects.preview.close();
  if(close)direct?.leave();
  if(!handset)hostPage.close();
  autoChoose=false;
  if(close){
    if(singleColumn())closePicker();else toggle(false);
  }
  if(!viaOverview){
    overview?.cancelJump();
    grouping.reveal(find(key)?.group,key);
  }
  if(id===key&&view){drawPicker();overview?.reveal();return}
  setChoice(key);
  target=find(id);
  drawPicker();
  heading(target?.entry.name||"对话","正在读取会话…");
  welcome("正在读取会话","");controls();
  sync();
}
picker.addEventListener("keydown",e=>{
  const more=e.target.closest(".session-more");
  if(!more||!["ArrowDown","ArrowUp"].includes(e.key))return;
  e.preventDefault();openActions(more,e.key==="ArrowUp");
});
picker.addEventListener("click",e=>{
  const more=e.target.closest("button[data-actions]");
  if(more){openActions(more);return}
  const host=e.target.closest("button[data-host]");
  if(host){hostPage.show(host.dataset.host);return}
  const button=e.target.closest("button[data-session],button[data-shortcut]");
  if(button)choose(button.dataset.session||button.dataset.shortcut);
});
function apply(data){
  const wasArchived=isArchived();
  groups=data.groups;
  overview?.directory();
  // Preserve an explicit target even if it has gone offline.
  if(!id&&autoChoose){
    const preferred=(phone?null:groups.find(g=>g.local))||(groups.length===1?groups[0]:null);
    const main=preferred?.sessions.find(s=>s.main);
    if(main){choose(main.id,false);return}
    if(groups.length)autoChoose=false;
  }
  target=find(id);
  if(wasArchived&&!isArchived())grouping.reveal(target?.group,id);
  if(!wasArchived&&isArchived()){
    media.leave();rememberDraft();
    if(editing?.id===id)appearance.close();
    mobile?.close();dismiss();closePanel();
  }
  drawPicker();
  if(home&&!id){if(!direct?.active())home.show();return}
  if(!target||!data.view){
    media.resetPreviews(true);view=null;list.replaceChildren();
    if(id){
      const saved=labels.get(id);
      heading(saved?.name||"会话暂不可用",(saved?"代理 "+saved.agent+" · ":"")+"已离线");
      welcome("等待代理重新连接","重连后会自动恢复。你也可以选择其他会话。");
    }else if(!groups.length){
      heading("对话","暂无会话");
      welcome("暂无可用会话","电脑上的代理上线后，会话会自动出现在这里。");
    }else{
      heading("选择会话","从列表中选择");
      welcome("选择一个会话",singleColumn()?"选择要使用的电脑和会话。":"从左侧的代理列表中选择会话。",singleColumn());
    }
    controls();return;
  }
  if(data.view.id!==id)throw Error("wrong session");
  const {entry,group}=target;
  const name=agentTitle(group);
  labels.set(id,{name:entry.name,agent:name});
  const fresh=view?.binding!==data.view.binding;
  view=data.view;
  const pending=unconfirmed.get(id);
  const received=pending&&view.turns?.some(t=>t.request===pending.request);
  if(received){
    if(drafts.get(id)===pending.draft&&input.value===pending.text){
      input.value="";media.clear();drafts.delete(id);size();
    }
    unconfirmed.delete(id);issue="";
  }else if(pending&&view.turns&&!pending.checked&&!pending.confirmed){
    issue=missingSend;
  }
  const status=isArchived()?"已归档":!group.ready?"未就绪":view.pending?"处理中":"已就绪";
  heading(entry.name,headerAgent(group),view.control||status==="已就绪"?"":status);
  sub.dataset.tip="代理 "+name+" · "+status;
  list.setAttribute("aria-label",name+" / "+entry.name+" 的消息");
  if(view.turns)render(view.turns,fresh||received);
  if(isArchived())welcome("暂无消息","此会话已归档。");
  else welcome(group.ready?"开始新对话":"会话离线",group.ready?"":"仍可查看记录和编辑草稿，重新上线后即可发送。");
  controls();
  overview?.reveal();
}
// A connection is shared by the directory, independent of the active session.
// Only a transition to an available agent can start a pulse. Keep the static SVG
// in place when motion is disabled, no logo is visible or the optional PNG fails.
let connected=false,connectionSerial=0;
function connection(available){
  if(connected===available)return;
  connected=available;
  const serial=++connectionSerial;
  if(!available||document.hidden||!document.getElementById("mark"))return;
  const reduced=matchMedia("(prefers-reduced-motion: reduce)");
  const marks=Array.from(document.querySelectorAll("svg.brand-icon")).filter(m=>m.getClientRects().length);
  if(reduced.matches||!marks.length)return;
  const strip=new Image();
  strip.onload=()=>{
    if(serial!==connectionSerial||document.hidden||reduced.matches||
        strip.naturalWidth!==128||strip.naturalHeight!==44*128)return;
    const surfaces=[];
    for(const mark of marks){
      if(!mark.getClientRects().length)continue;
      const canvas=document.createElement("canvas"),ctx=canvas.getContext("2d");
      if(!ctx)continue;
      canvas.width=canvas.height=128;
      canvas.className="brand-icon";
      canvas.setAttribute("aria-hidden","true");
      mark.replaceWith(canvas);
      surfaces.push({canvas,mark,ctx});
    }
    if(!surfaces.length)return;
    const start=performance.now();
    let last=-1;
    function draw(now){
      const frame=Math.max(0,Math.floor((now-start)*44/1460));
      if(frame>=44||serial!==connectionSerial||document.hidden||reduced.matches){
        for(const {canvas,mark} of surfaces)canvas.replaceWith(mark);
        return;
      }
      if(frame!==last){
        for(const {ctx} of surfaces){
          ctx.clearRect(0,0,128,128);
          ctx.drawImage(strip,0,128*frame,128,128,0,0,128,128);
        }
        last=frame;
      }
      requestAnimationFrame(draw);
    }
    draw(start);
  };
  strip.src="/42c-flow.png";
}
async function sync(packet,owner,parts){
  if(!packet&&(document.hidden||posting))return;
  let seq=++cycle;
  const key=id,creating=packet?.op==="create-session";
  clearTimeout(poll);
  const ac=new AbortController();
  let timeout;
  const changing=packet?.op==="new-context";
  const moving=packet?.op==="archive"||packet?.op==="unarchive";
  const pinning=packet?.op==="pin"||packet?.op==="unpin";
  const groupingEdit=grouping.isEdit(packet?.op);
  const organizing=moving||pinning||groupingEdit;
  const controlling=packet?.op==="pause"||packet?.op==="resume",cancelling=packet?.op==="cancel-call";
  const styling=packet?.op==="appearance",configuring=packet?.op==="configure";
  if(packet){posting=organizing?"directory":creating?"create":configuring?"configure":styling?"appearance":changing?"new-context":controlling?"control":cancelling?"cancel":true;issue="";controls()}
  try{
    if(parts){
      try{await media.upload(packet,parts,()=>seq===cycle&&id===key)}
      catch(e){
        if(seq===cycle){unconfirmed.delete(key);issue=e.message}
        return;
      }
      if(seq!==cycle||id!==key)return;
    }
    timeout=setTimeout(()=>ac.abort(),parts?60000:8500);
    const headers={"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1"};
    if(owner||key)headers["X-Rewire-Session"]=owner||key;
    if(!packet&&view?.revision)headers["X-Rewire-Revision"]=view.revision;
    if(packet)headers["Content-Type"]="application/json";
    const res=await sessionFetch({cache:"no-store",signal:ac.signal,headers,method:packet?"POST":"GET",body:packet?JSON.stringify(packet):undefined});
    const data=await res.json();
    // Ignore late reads and POST replies from a session that is no longer displayed.
    if(seq!==cycle||key!==id)return;
    canWrite=res.headers.get("X-Rewire-Access")==="write";
    if(groupingEdit){grouping.finish(packet,owner,res.ok,data);return}
    if(organizing){
      if(!res.ok){
        notice(({busy:"请等任务结束后再归档","main-session":"主会话不支持该操作","stale-archive":"会话已变化，请核对列表",
          "stale-pin":"置顶状态已变化，请核对列表",archived:"会话已归档",restricted:"此设备仅可查看会话"})[data.reason]||"操作未生效，请核对会话列表");
        return;
      }
      if(pinning){
        const entry=find(owner)?.entry,pin=packet.op==="pin";
        if(!data.ok||data.id!==owner||!data.pinBinding||!Number.isSafeInteger(data.pinOrder)
          ||(data.pinOrder>0)!==pin||entry?.pinBinding!==packet.binding)throw Error();
        entry.pinOrder=data.pinOrder;entry.pinBinding=data.pinBinding;
        drawPicker();
        notice(pin?"会话已置顶":"已取消置顶");
        const row=picker.querySelector('[data-shortcut="'+owner+'"]')||picker.querySelector('[data-session="'+owner+'"]');
        row?.scrollIntoView({block:"nearest"});
        return;
      }
      const archiving=packet.op==="archive";
      if(!data.ok||data.id!==owner||!data.archiveBinding||isArchived(data)!==archiving)throw Error();
      if(!archiving)inArchive=false;
      notice(archiving?"会话已归档":"已移回会话列表",archiving?data:null);
      return;
    }
    if(!res.ok){
      if(!packet||!data.reason)throw Error();
      if(data.reason==="archived"){
        unconfirmed.delete(key);issue="会话已归档，本次操作未执行。";view=null;return;
      }
      if(creating){
        editing.error=({"session-exists":"名称已被使用，请换个名称或打开已有会话。","invalid-appearance":"请核对会话名称和图标。",
          "stale-group":"分组已变化，请取消后重新选择分组。",
          reconnected:"电脑已重新连接，请重新打开新建窗口。",missing:"电脑已离线。","not-ready":"代理还未就绪。"})[data.reason]||"未能新建会话，请核对电脑状态。";
        return;
      }
      if(configuring){
        issue=({busy:"会话仍在处理请求，空闲后可切换执行器。","stale-profile":"设置已变化，请核对后再试。","invalid-profile":"当前配置不可用，请重新选择。",restricted:"此设备仅可查看模型设置。",reconnected:"会话连接已变化，请重新打开设置。"})[data.reason]||"未能保存设置，请核对代理状态。";
        view=null;return;
      }
      if(styling){
        issue=({"stale-appearance":"名称或图标已在其他地方更改，请核对后再试。","invalid-appearance":"请核对会话名称和图标。",reconnected:"会话连接已更新，请重新打开设置。"})[data.reason]||"名称和图标未保存，请核对会话状态。";
        view=null;return;
      }
      if(cancelling){
        issue=({"stale-call":"这次调用已结束，其他调用未受影响。","stale-control":"会话状态已变化，请核对当前调用。","upgrade-required":"请先更新执行电脑上的 Rewire。",reconnected:"会话已重新连接，请核对当前调用。"})[data.reason]||"未能取消，请核对会话状态。";
        view=null;return;
      }
      if(controlling){
        issue=({"stale-control":"暂停状态已变化，请核对后再试。","upgrade-required":"请先更新执行电脑上的 Rewire。","reconnected":"会话连接已变化，请刷新后再试。"})[data.reason]||"操作未生效，请核对会话状态。";
        view=null;return;
      }
      if(changing){
        issue=({busy:"会话还有任务在处理，请等它结束后再开启。","not-ready":"执行器尚未就绪。",reconnected:"会话连接或上下文已变化，请核对后再开启。",missing:"会话已离线。","no-context":"当前会话已经是新上下文。","stale-context":"会话已变化，请核对最新消息后再开启。",storage:"无法保存上下文分隔，请检查服务端存储。"})[data.reason]||"未能开启，请核对会话状态。";
        view=null;return;
      }
      if(packet.op==="web-retry"){
        issue="暂时无法重试语音转录，请核对会话和上下文。";view=null;return;
      }
      unconfirmed.delete(key);
      issue=({"invalid-attachment":"附件无法提交，草稿已保留，请检查后重试。","queue-full":"等待的调用过多，请稍后发送。","not-ready":"执行器暂未就绪，请稍后发送。",busy:"当前会话正在处理上一条消息，请稍后再发。",reconnected:"连接已更新，请确认所选会话后再发。",missing:"会话已离线，消息未发送。","invalid-message":"请输入 1 至 8000 个字符。"})[data.reason]||"发送失败，请检查连接。";
      view=null;
      return;
    }
    if(!Array.isArray(data.groups))throw Error();
    if(parts&&(data.view?.id!==key||data.view.binding!==packet.binding||
        !data.view.turns?.some(t=>t.request===packet.request)))throw Error();
    if(creating){
      direct?.leave();
      if(foldedHosts.has(owner))setHostFold(owner,false);
      if(!handset)hostPage.close();
      const group=data.groups.find(g=>g.sessions.some(s=>s.main&&s.id===owner));
      const created=group?.sessions.find(s=>s.id===data.view?.id);
      if(group?.createBinding!==packet.binding||!created||created.main||find(created.id)||
        created.name!==packet.name||created.icon!==packet.icon||!data.view.binding||!Array.isArray(data.view.turns))throw Error();
      if(packet.folder&&group.outline?.members[created.id]!==packet.folder)throw Error();
      grouping.reveal(group,created.id);
      autoChoose=false;
      setChoice(created.id);
      seq=cycle;
      if(singleColumn())closePicker();else toggle(false);
    }
    if(configuring&&(data.view?.id!==key||!data.view.binding||data.view.execution?.serial!==packet.serial+1
      ||(data.view.binding!==packet.binding)!==(executorOf(view.execution.current)!==executorOf(packet.settings))
      ||executorOf(data.view.execution.current)!==executorOf(packet.settings)
      ||Object.keys(packet.settings).some(k=>data.view.execution.current[k]!==packet.settings[k])))throw Error();
    if(styling){
      const entry=data.groups.flatMap(g=>g.sessions).find(s=>s.id===key);
      if(data.view?.id!==key||data.view.binding!==packet.binding||entry?.name!==packet.name
        ||entry.icon!==packet.icon||entry.appearanceVersion!==packet.appearanceVersion+1)throw Error();
    }
    if(cancelling&&(data.view?.id!==key||data.view.binding!==packet.binding||!data.view.control||
        data.view.control.currentCall?.id===packet.callId&&data.view.control.currentCall.canCancel))throw Error();
    if(controlling&&(data.view?.id!==key||data.view.binding!==packet.binding||data.view.control?.paused!==(packet.op==="pause")||data.view.control.version===packet.controlVersion))throw Error();
    if(changing&&(!data.view?.stored||!data.view.binding||data.view.binding===packet.binding
        ||!data.view.revision||data.view.revision===packet.revision||data.view.turns?.at(-1)?.contextAfter!==true))throw Error();
    apply(data);
    connection(data.groups.some(g=>g.ready&&g.sessions.some(s=>s.online!==false)));
  }catch{
    if(seq!==cycle)return;
    if(groupingEdit){grouping.failed("操作结果暂未确认，请先核对分组。");return}
    if(organizing){notice("结果暂未确认，请核对会话列表");return}
    if(!packet){connection(false);overview?.offline()}
    if(creating&&editing){
      editing.error="尚未确认创建结果，请先核对会话列表。";
      return;
    }
    if(configuring)issue="设置保存结果暂未确认，请核对当前模型。";
    else if(styling)issue="保存结果暂未确认，请核对名称和图标。";
    else if(changing)issue="开启结果暂未确认，请查看会话末尾的分隔提示。";
    else if(cancelling)issue="取消结果暂未确认，请核对当前调用。";
    else if(controlling)issue="操作结果暂未确认，请核对会话状态。";
    else if(packet)issue=uncertainSend;
    view=null;
    heading(title.textContent,"服务暂不可用，正在重试");
    el("room-status").textContent="";
    welcome("正在重连","请检查与 Rewire 服务的连接。");
    if(home&&!id&&!direct?.active())home.show(true);
  }finally{
    clearTimeout(timeout);
    if(seq===cycle){
      posting=false;controls();
      if(overview)drawPicker();
      if(packet&&!organizing&&!controlling&&!cancelling&&!styling&&!configuring&&!appearance.open&&view&&target?.group.ready&&!matchMedia("(pointer: coarse)").matches)input.focus({preventScroll:true});
      if(!document.hidden)poll=setTimeout(()=>sync(),organizing?0:view?.pending||packet||view?.control?.currentCall?1100:3000);
    }
  }
}
function submit(){
  if(isArchived()||appearance.open||dialog.open||el("host-dialog").open||phonePicker.open||mobile?.isOpen()||editor||send.disabled||!view||view.id!==id)return;
  const text=input.value,draft=rememberDraft();
  let pending=unconfirmed.get(id);
  if(!pending||pending.text!==text||((pending.draft?.parts||draft?.parts)&&pending.draft!==draft)){
    const request=Array.from(crypto.getRandomValues(new Uint8Array(16)),n=>n.toString(16).padStart(2,"0")).join("");
    pending={request,text};
    unconfirmed.set(id,pending);
  }
  pending.draft=draft;
  if(overview)pending.checked=false;
  const packet={request:pending.request,text,binding:view.binding};
  if(draft?.parts)packet.op="web-send";
  sync(packet,null,draft?.parts);
}
input.addEventListener("input",()=>{
  rememberDraft(true);
  size();issue="";controls();
});
// Keep desktop Enter semantics when the textarea becomes a mixed draft.
// Buttons embedded in chips and IME candidate confirmation own their Enter key.
function sendOnEnter(e){
  if(handset||e.target!==e.currentTarget||e.defaultPrevented||e.key!=="Enter"||e.shiftKey||e.isComposing||e.keyCode===229)return;
  e.preventDefault();
  if(!e.repeat)submit();
}
input.addEventListener("keydown",sendOnEnter);
send.addEventListener("click",submit);
function resume(){
  if(document.hidden){clearTimeout(poll);progress.clear();return}
  if(!posting)sync();
}
document.addEventListener("visibilitychange",resume);
window.addEventListener("pagehide",()=>progress.clear());
window.addEventListener("pageshow",event=>{if(event.persisted)resume()});
window.addEventListener("online",resume);
if(location.hash&&["#session","#glossary","#updates","#top"].includes(location.hash))
  history.replaceState(history.state,"",location.pathname+location.search);
// Only delay visual feedback. Native taps, scrolling and the queue drag keep their own handlers.
function setupPhonePresses(){
  let press=null;
  const passive={capture:true,passive:true};
  function release(){
    if(!press)return;
    clearTimeout(press.timer);
    press.button.classList.remove("pressing");
    press=null;
  }
  document.addEventListener("pointerdown",e=>{
    release();
    if(!e.isPrimary||e.button!==0)return;
    const button=e.target.closest('button,[role="button"]');
    if(!button||button.matches(':disabled,[aria-disabled="true"]'))return;
    const scroller=button.closest("#phone-home")||button.closest("#session-list,.sheet-body,#history,#mixed-editor,#phone-steps,#queue-rows,#welcome,#dm-list,#dm-feed,#group-menu,#archive-menu");
    press={button,scroller,id:e.pointerId,x:e.clientX,y:e.clientY};
    const show=()=>{
      if(button.isConnected&&!button.disabled)button.classList.add("pressing");
    };
    if(scroller&&e.pointerType!=="mouse")press.timer=setTimeout(show,80);
    else show();
  },passive);
  document.addEventListener("pointermove",e=>{
    if(!press||press.id!==e.pointerId)return;
    const {button,scroller,x,y}=press;
    // Touch capture keeps the original target even after the finger leaves the button.
    if((scroller&&Math.hypot(e.clientX-x,e.clientY-y)>=8)||
        !button.contains(document.elementFromPoint(e.clientX,e.clientY)))release();
  },passive);
  for(const type of ["pointerup","pointercancel","lostpointercapture"]){
    document.addEventListener(type,e=>{if(press?.id===e.pointerId)release()},passive);
  }
  document.addEventListener("scroll",e=>{if(press?.scroller===e.target)release()},passive);
  document.addEventListener("visibilitychange",release);
  window.addEventListener("blur",release);
  window.addEventListener("pagehide",release);
}
// Some touch browsers skip overscroll containment on a panel that fits its contents.
// Only let a vertical gesture travel as far as the dialog it started in.
function setupPhoneDialogScroll(){
  for(const panel of document.querySelectorAll("dialog")){
    function contain(event,dy){
      if(!event.cancelable||!dy||window.visualViewport?.scale>1.01)return;
      for(let node=event.target;node;node=node.parentElement){
        const limit=node.scrollHeight-node.clientHeight;
        if(limit>0&&(dy>0?node.scrollTop<limit:node.scrollTop>0)&&
            /^(auto|scroll)$/.test(getComputedStyle(node).overflowY))return;
        if(node===panel)break;
      }
      event.preventDefault();
    }
    let previous;
    const single=e=>e.touches.length===1?e.touches[0]:null;
    panel.addEventListener("touchstart",e=>{previous=single(e)},{passive:true,capture:true});
    panel.addEventListener("touchmove",e=>{
      const from=previous;
      previous=single(e);
      if(!from||!previous)return;
      const dy=from.clientY-previous.clientY;
      if(Math.abs(dy)>Math.abs(from.clientX-previous.clientX))contain(e,dy);
    },{passive:false,capture:true});
    panel.addEventListener("wheel",e=>{
      if(!e.ctrlKey&&Math.abs(e.deltaY)>Math.abs(e.deltaX))contain(e,e.deltaY);
    },{passive:false});
  }
}
// Keep one directory, including its archive navigation, across both phone views.
function mountPhoneDirectory(container){
  if(direct){
    const tabs=el("directory-tabs");
    if(container===phonePicker)el("picker-close").before(tabs);
    else container.append(tabs);
    container.append(direct.section);
  }
  container.append(archiveBack,picker,archiveOpen);
}
function archiveNavigation(){
  archiveOpen.hidden=showChats||inArchive||!groups.some(g=>Array.isArray(g.archivedSessions));
  archiveBack.hidden=showChats||!inArchive;
}
function directoryTab(chats){
  if(!handset||!direct)return;
  showChats=chats;
  picker.hidden=chats;
  direct.section.hidden=!chats;
  el("sessions-tab").setAttribute("aria-pressed",String(!chats));
  el("chats-tab").setAttribute("aria-pressed",String(chats));
  el("picker-title").textContent=chats?"账号聊天":"切换会话";
  archiveNavigation();
}
// The phone layout reuses the live controls and their existing permission checks.
function setupPhone(){
  const root=document.documentElement,bar=el("phone-caption"),details=el("phone-details"),more=el("phone-more");
  const sheet=el("phone-sheet"),heading=el("sheet-title"),back=el("sheet-back");
  const info=el("phone-info"),actions=el("phone-actions"),state=el("presence");
  const config=el("phone-config"),quickModel=el("phone-model"),quickUsage=el("phone-usage");
  const viewport=window.visualViewport;
  root.classList.add("handset");
  setupPhonePresses();
  setupPhoneDialogScroll();
  el("picker-open").hidden=true;
  bar.hidden=false;
  // Tapping the static mark should not take focus from a draft.
  bar.querySelector(".brand-icon").addEventListener("pointerdown",e=>e.preventDefault());
  el("caption").setAttribute("aria-label","当前会话");
  info.querySelector(".sheet-identity").append(state);
  info.append(strip);
  details.after(togglePause);
  el("install").removeAttribute("role");
  menuAppearance.after(el("install"));
  mountPhoneDirectory(phonePicker);
  room.append(archiveNotice);
  room.querySelector(".picker-foot").remove();
  phonePicker.querySelector(".sheet-head").append(el("picker-close"));
  phonePicker.addEventListener("cancel",e=>{e.preventDefault();if(inArchive&&!showChats)showArchive(false);else closePicker()});
  onBackdrop(phonePicker,closePicker);
  actionSheet.append(archiveMenu,el("group-menu"));
  for(const item of actionSheet.querySelectorAll("[role]"))item.removeAttribute("role");
  const dismissActions=()=>{hideActions(true);grouping.hideMenu(true)};
  el("session-actions-close").addEventListener("click",dismissActions);
  actionSheet.addEventListener("cancel",e=>{e.preventDefault();dismissActions()});
  onBackdrop(actionSheet,dismissActions);
  quickModel.addEventListener("click",()=>openPanel(model,modelPanel));
  quickUsage.addEventListener("click",()=>openPanel(usage,usagePanel));
  input.setAttribute("enterkeyhint","enter");
  send.removeAttribute("aria-keyshortcuts");
  // Preserve the draft selection without cancelling WebKit's synthesized tap.
  for(const surface of [send,activity])surface.addEventListener("mousedown",e=>{
    if(e.target.closest("button")&&(document.activeElement===input||document.activeElement===media.box))e.preventDefault();
  });

  // A shortcut opens the requested panel directly. Save/cancel returns to chat.
  let direct=false;
  function panelChanged(){
    const panel=!modelPanel.hidden?modelPanel:!usagePanel.hidden?usagePanel:null;
    if(!panel&&direct){
      direct=false;
      if(sheet.open)sheet.close();
    }
    sheet.toggleAttribute("data-panel",!!panel);
    const choices=panel===modelPanel&&el("back-options");
    back.hidden=panel?(direct&&!choices):info.hidden;
    heading.textContent=choices?choices.textContent:panel?panel.getAttribute("aria-label"):info.hidden?"更多操作":"会话详情";
    back.setAttribute("aria-label",choices?"返回模型设置":panel?"返回会话详情":"返回更多操作");
    sheet.querySelector(".sheet-body").scrollTop=0;
  }
  function show(section){
    if(!sheet.open)direct=!modelPanel.hidden||!usagePanel.hidden;
    info.hidden=section!==info;
    actions.hidden=section!==actions;
    panelChanged();
    if(!sheet.open)sheet.showModal();
    heading.focus({preventScroll:true});
  }
  function close(){
    if(!sheet.open)return;
    sheet.close();
    closePanel();
  }
  details.addEventListener("click",()=>show(info));
  more.addEventListener("click",()=>show(actions));
  back.addEventListener("click",()=>{
    if(editor&&editor.page!=="overview")el("back-options").click();
    else if(modelPanel.hidden&&usagePanel.hidden)show(actions);
    else closePanel(true);
  });
  el("sheet-close").addEventListener("click",close);
  sheet.addEventListener("cancel",e=>{e.preventDefault();close()});
  onBackdrop(sheet,close);
  // Release the modal before opening the appearance or installation dialog.
  actions.addEventListener("click",e=>{
    const button=e.target.closest("button");
    if(button&&button!==details)close();
  },true);
  function update(){
    const c=isArchived()?null:view?.control,device=sub.textContent;
    details.disabled=!view||view.id!==id;
    if(info.hidden===false&&details.disabled)close();
    if(!c){
      state.dataset.state="offline";
      state.textContent=el("room-status").textContent;
      state.title=state.textContent;
    }
    state.hidden=!state.textContent;
    el("phone-agent").textContent=device;
    el("sheet-name").textContent=title.textContent;
    el("sheet-agent").textContent=device;
    togglePause.hidden=!c||!canWrite;
    config.hidden=!c;
    if(!c)return;
    quickModel.hidden=model.hidden;
    quickModel.disabled=model.disabled||!view.binding;
    if(!model.hidden){
      el("phone-model-name").textContent=el("model-title").textContent;
      el("phone-effort").textContent=el("effort").textContent;
      el("phone-fast").hidden=!view.execution.current.fast;
      quickModel.setAttribute("aria-label",model.getAttribute("aria-label"));
    }
    quickUsage.disabled=usage.disabled;
    quickUsage.setAttribute("aria-label",usage.getAttribute("aria-label"));
    quickUsage.classList.toggle("nearly-full",usage.classList.contains("nearly-full"));
    el("phone-percent").textContent=el("percent").textContent;
  }

  // A software keyboard can shrink the visual viewport without changing 100dvh.
  // Keep a reader's scroll position. Follow the bottom only if already there.
  let beforeKeyboard=0;
  for(const field of [input,media.box]){
    field.addEventListener("focus",()=>{beforeKeyboard=viewport?.height||innerHeight});
    field.addEventListener("blur",()=>{beforeKeyboard=0;resize()});
  }
  function fit(){
    if(viewport&&Math.abs(viewport.scale-1)>.01)return;
    const h=viewport?.height||innerHeight,top=viewport?.offsetTop||0;
    const old=list.scrollTop,atEnd=list.scrollHeight-old-list.clientHeight<32;
    root.style.setProperty("--phone-height",h+"px");
    root.style.setProperty("--phone-top",top+"px");
    root.classList.toggle("keyboard",Math.max(beforeKeyboard,innerHeight)-h>100);
    root.classList.toggle("short-view",h<480);
    const active=document.activeElement;
    if(active?.matches("#appearance-name,#group-name,#project-name,#project-path")){
      active.scrollIntoView({block:"nearest",inline:"nearest"});
    }
    size();
    progress.fit();
    list.scrollTop=atEnd?list.scrollHeight:old;
  }
  let frame;
  function resize(){
    if(!frame)frame=requestAnimationFrame(()=>{frame=0;fit()});
  }
  viewport?.addEventListener("resize",resize);
  viewport?.addEventListener("scroll",resize);
  window.addEventListener("resize",resize);
  window.addEventListener("pageshow",resize);
  fit();
  return {update,close,panelChanged,showInfo:()=>show(info),isOpen:()=>sheet.open};
}
/* @PHONE_MEDIA@ */
/* @PHONE_ACTIVITY@ */
/* @JOURNAL@ */
/* @PHONE_HOST@ */
/* @PHONE_HOME@ */
const journal=createJournal();
const progress=createActivity();
const media=createMedia();
media.box.addEventListener("keydown",sendOnEnter);
const hostPage=createHostPage();
const mobile=handset?setupPhone():null;
const home=handset?createPhoneHome():null;
// Match the Windows owner workspace, even in a narrow desktop window.
// Only mobile owners mount private chats here. Members use web-account.js.
if(phone&&window.mountRewireChats){
  let position;
  direct=window.mountRewireChats({
    handset,
    unread(total){
      if(!handset)return;
      const count=el("chats-unread");
      count.hidden=!total;count.textContent=total?String(total):"";
      opener.classList.toggle("dm-unread",!!total);
      if(total)opener.setAttribute("aria-describedby","chats-tab");
      else opener.removeAttribute("aria-describedby");
    },
    beforeEnter(){
      projects.preview.close();
      const top=list.scrollTop;
      position={id,top,pinned:list.scrollHeight-top-list.clientHeight<95};
      media.leave();rememberDraft();
    },
    enter(){
      hostPage.close();
      toggle(false);
      home?.close();
      directoryTab(false);
      drawPicker();
    },
    leave(back){
      document.title="Rewire · "+title.textContent;
      drawPicker();layout();size();
      if(position?.id===id)list.scrollTop=position.pinned?list.scrollHeight:position.top;
      position=null;
      if(handset){
        directoryTab(!!back);
        if(!id)home.show();
        else if(back)toggle(true);
      }
    }
  });
  if(handset){
    mountPhoneDirectory(phonePicker);
    el("directory-tabs").hidden=false;
    el("sessions-tab").addEventListener("click",()=>directoryTab(false));
    el("chats-tab").addEventListener("click",()=>directoryTab(true));
    phonePicker.addEventListener("close",()=>{if(!phonePicker.open)directoryTab(false)});
    directoryTab(false);
  }
}
setChoice(readChoice());
autoChoose=!id;
heading("对话","正在连接…");
welcome("正在查找会话","");
toggle(false);controls();resume();
})();
