'use strict';
if(location.protocol!=='file:'){
  document.querySelector('.downloads').hidden=true;
  document.querySelector('.path').hidden=false;
  if(window!==window.top)document.querySelectorAll('a[target=_blank]').forEach(a=>{
    const ref=document.createElement('strong');ref.textContent=a.textContent;ref.title=a.href;a.replaceWith(ref);
  });
}
const $ = id => document.getElementById(id);
const el = (tag,text,cls) => {
  const e=document.createElement(tag);
  if (text!==undefined) e.textContent=text;
  if (cls) e.className=cls;
  return e;
};
function icon(name){
  const ns='http://www.w3.org/2000/svg', svg=document.createElementNS(ns,'svg');
  const use=document.createElementNS(ns,'use');
  use.setAttribute('href','#rw-'+name);svg.append(use);svg.setAttribute('aria-hidden','true');
  if (name==='spinner') svg.classList.add('spin');
  return svg;
}
function button(name,fn,symbol){
  const b=el('button',symbol?undefined:name,symbol?'icon':'');
  b.type='button'; if(symbol)b.dataset.tip=name; b.setAttribute('aria-label',name);b.onclick=fn;
  if (symbol) b.append(icon(symbol));
  return b;
}
const narrow=matchMedia('(width < 740px)');
const frame=document.querySelector('.frame');
let groups, threads, selected, settings, homonym, nextId, pendingTimers=[];
function example(id,group,name,turns=[],draft='',state='normal'){
  return {id,group,name,turns,draft,state,profile:{...defaults}};
}
function reset(){
  fold(false); pendingTimers.forEach(clearTimeout);pendingTimers=[];
  groups=[{name:'办公室',local:true},{name:'笔记本',local:false}];
  threads=[
    example('a1',0,'主会话',[['今天有哪些安排？','上午整理周报，下午核对演示材料。']]),
    example('a2',0,'开发',[['运行桌面端的回归测试。',null]],'','busy'),
    example('b1',1,'主会话',[['演示文件放在哪里？','在笔记本的工作目录里，文件夹名叫「周五演示」。']]),
    example('b2',1,'开发',[
      ['帮我梳理一下这次更新的变化。','现在可以在同一个窗口切换代理。每个会话都会保留自己的草稿。'],
      ['切到笔记本后，办公室的任务会停吗？','不会。办公室会继续运行测试。你在这里发送的新消息，会交给笔记本上的「开发」会话。']
    ],'接着看一下笔记本上的改动。'),
    example('b3',1,'演示准备')
  ];
  nextId=10;homonym=false;settings=false;local=null;selected=threads[3];
  $('demo').classList.remove('full');$('max-win').replaceChildren(icon('window-maximize'));
  $('max-win').setAttribute('aria-label','最大化');wake();draw();
}
function same(){return homonym||groups[0].name===groups[1].name}
function agent(g){
  if(!same()) return groups[g].name;
  return g===0?groups[0].name+' · 本机':groups[0].name+' · 72B4';
}
function full(t){return agent(t.group)+' / '+t.name}
function drawer(open){
  const visible=open&&narrow.matches;
  frame.classList.toggle('open',visible);$('shade').hidden=!visible;
  $('pane').inert=visible;
  if(visible)$('hide-rail').focus();
}
function directory(){
  const area=$('groups'),offset=area.scrollTop;area.replaceChildren();
  for(const [i,g] of groups.entries()){
    const h=el('div',undefined,'group');
    const name=el('strong',same()?groups[0].name:g.name);name.dataset.tip=agent(i);
    h.append(icon(i?'laptop':'monitor'),name);
    if(g.local)h.append(el('small','本机'));
    else if(same())h.append(el('small','72B4'));
    if(g.offline)h.append(el('small','离线'));
    if(g.local&&!g.offline)h.append(button('新建本机会话',()=>leaveSettings(create),'add'));
    area.append(h);
    for (const t of threads.filter(t=>t.group===i)){
      const active=t===selected&&!settings;
      const state=g.offline?'离线':t.state==='busy'?'处理中':'';
      const b=button(full(t)+(state?' · '+state:''),()=>leaveSettings(()=>{
        selected=t;settings=false;drawer(false);draw();
        if(narrow.matches)$('show-rail').focus();
        else area.querySelector('[aria-current=true]')?.focus({preventScroll:true});
      }));
      b.className='session';b.setAttribute('aria-current',String(active));b.replaceChildren(el('span',t.name));
      if(!active&&state==='处理中')b.append(icon('spinner'));
      area.append(b);
    }
  }
  area.scrollTop=offset;
  $('settings').setAttribute('aria-current',String(settings));
}
function resize(){
  const ta=$('draft');ta.style.height='auto';ta.style.height=ta.scrollHeight+'px';
}
function canSend(t){return !settings&&t.draft.trim()&&!groups[t.group].offline&&t.state!=='busy'&&[...t.draft.trim()].length<=8000}
function status(){
  const t=selected,box=$('notice');box.hidden=true;box.replaceChildren();box.className='';
  const show=(msg,err=false,action='',fn=null)=>{
    box.hidden=false;box.classList.toggle('error',err);box.append(el('span',msg));
    if(action)box.append(button(action,fn));
  };
  if(groups[t.group].offline)show('目标已离线，草稿已保留。',false,'模拟重连',()=>{groups[t.group].offline=false;draw();$('draft').focus()});
  else if(t.state==='failed')show('消息未发送，内容已保留。请核对后重新发送。',true);
  else if(t.state==='unsaved')show('本轮记录未能保存，请先复制需要保留的内容。',true);
  else if([...t.draft.trim()].length>8000)show('消息超过 8,000 字，请拆分发送。',true);
  const context=$('composer-context'), enabled=!!canStartContext(t);
  context.setAttribute('aria-disabled',String(!enabled));
  context.tabIndex=enabled?0:-1;
  context.dataset.tip=enabled?'保留聊天记录，从下一条消息开始使用新上下文'
    :t.state==='busy'?'请等待当前任务结束'
    :groups[t.group].offline?'请先选择可用的会话'
    :!t.turns.length||t.turns.at(-1)[2]?'当前已是新上下文':'当前会话暂时无法开启新上下文';
  $('send').disabled=!canSend(t);$('send').dataset.tip=canSend(t)?'发送  Enter':t.draft.trim()?'暂不可发送':'输入消息后即可发送';
  $('draft').placeholder=t.state==='busy'&&!groups[t.group].offline?'可以先写下一条消息':'输入消息…';
}
function draw(){
  directory();
  const t=selected;
  $('scenario').value=groups[t.group].offline?'offline':homonym?'same':(t.state==='normal'&&!t.turns.length?'empty':t.state);
  $('scenario').disabled=settings;
  for(const id of ['messages','write'])$(id).hidden=settings;
  $('preferences').hidden=!settings;
  if(settings){showSettings();return}
  $('target').replaceChildren(el('span',same()?groups[0].name:agent(t.group)));
  if(same())$('target').append(el('small',t.group?'72B4':'本机'));
  $('target').append(el('i','/'),el('strong',t.name));
  $('target').dataset.tip=full(t);$('draft').setAttribute('aria-label','发消息给 '+full(t));
  const log=$('messages');log.replaceChildren();
  log.classList.toggle('empty',!t.turns.length&&t.state!=='busy');
  if(log.classList.contains('empty')){
    const e=el('div');e.append(el('h2','从这里开始'),el('p','写下你想交给'+agent(t.group)+'的第一件事。'));log.append(e);
  }
  for(const [q,a,boundary] of t.turns){
    const pair=el('div',undefined,'turn');pair.append(el('p',q,'mine'));
    if(a!==null)pair.append(el('p',a));
    if(boundary)pair.append(el('div','新上下文从这里开始','context-after'));
    log.append(pair);
  }
  if(t.state==='busy'&&!groups[t.group].offline){
    const p=el('p',undefined,'pending');p.append(icon('spinner'),'正在处理…');
    if(!log.lastElementChild)log.append(el('div',undefined,'turn'));
    log.lastElementChild.append(p);
  }
  refreshProfile(); $('draft').value=t.draft;resize();status();
  log.scrollTop=log.scrollHeight;
}
$('draft').oninput=e=>{selected.draft=e.target.value;resize();status()};
$('draft').onkeydown=e=>{
  if(e.key==='Enter'&&!e.shiftKey&&!e.isComposing&&e.keyCode!==229){
    e.preventDefault();$('send').click();
  }
};
$('send').onclick=e=>{
  e.preventDefault();const t=selected;
  if(!canSend(t))return;
  const pair=[t.draft.trim(),null],where=full(t);
  t.turns.push(pair);t.draft='';t.state='busy';draw();$('draft').focus();
  pendingTimers.push(setTimeout(()=>{
    pair[1]='模拟消息已送达「'+where+'」。没有调用真实代理。';
    if(t.state==='busy')t.state='normal';
    if(t===selected&&!settings)draw();else directory();
  },1350));
};
function valid(n){return /^[\p{L}\p{N}_-]{1,64}$/u.test(n)}
const invalid='请使用 1–64 个字母、汉字、数字、下划线或短横线。';
function canStartContext(t){
  const last=t.turns.at(-1);
  return !settings&&!groups[t.group].offline&&t.state!=='busy'&&t.state!=='unsaved'&&last&&last[1]!==null&&!last[2];
}
function startContext(){
  const t=selected, last=t.turns.at(-1);
  if(!canStartContext(t))return;
  dismissTip();
  $('context-name').textContent=full(t);
  $('context-confirm').onclick=()=>{
    $('context').close();
    if(selected!==t||last!==t.turns.at(-1)||!canStartContext(t))return;
    last[2]=true;draw();
  };
  $('context').showModal();
}
$('composer-context').onclick=startContext;
$('context-cancel').onclick=()=>$('context').close();
function create(){
  $('newname').value='';$('newerror').textContent='';
  $('where').textContent='在「'+groups[0].name+'」中创建，重名时打开已有会话。';
  $('create').showModal();$('newname').focus();
}
$('cancel').onclick=()=>$('create').close();
$('newname').onkeydown=e=>{
  if(e.key==='Enter'&&!e.isComposing&&e.keyCode!==229){e.preventDefault();$('confirm-create').click()}
};
$('confirm-create').onclick=e=>{
  e.preventDefault();const name=$('newname').value.trim();
  if(!valid(name)){$('newerror').textContent=invalid;return}
  selected=threads.find(t=>t.group===0&&t.name===name);
  if(!selected){selected=example('new'+nextId++,0,name);threads.push(selected)}
  $('create').close();settings=false;drawer(false);draw();$('draft').focus();
};
let local, onLeaving;
function leaveSettings(next){
  const finish=()=>{
    if(settings){settings=false;local=null;drawer(false);draw()}
    next();
  };
  if(!settings||!local?.dirty()){finish();return}
  onLeaving=finish;
  $('leave').showModal();
}
$('stay').onclick=()=>$('leave').close();
$('discard').onclick=()=>{$('leave').close();onLeaving()};
$('save-leave').onclick=()=>{$('leave').close();if(local.save())onLeaving()};
function showSettings(){
  if(local&&$('preferences').contains(local.field))return;
  $('target').replaceChildren(el('strong','本机设置'),el('small','已就绪','ready'));delete $('target').dataset.tip;
  const content=el('div'),identity=el('section'),more=el('section'),running=el('section');
  const field=el('input'),caption=el('label','代理名'),result=el('output');
  field.id='agent-name';caption.htmlFor=field.id;field.value=groups[0].name;
  let file=false;
  const dirty=()=>field.value!==groups[0].name||file;
  const submit=button('保存',()=>save());submit.className='solid';
  const marker=el('small'), state=el('small','待恢复默认版');
  function update(){
    result.textContent='';
    marker.textContent=dirty()?'未保存':'';
    submit.disabled=!dirty();
    state.hidden=!file;
    restore.textContent=file?'撤销':'恢复默认版';
    restore.setAttribute('aria-label',restore.textContent);
  }
  function save(){
    const name=field.value.trim();
    if(!valid(name)){result.textContent=invalid;field.focus();return false}
    groups[0].name=field.value=name;file=false;directory();update();marker.textContent='已保存';return true;
  }
  field.oninput=update;local={field,dirty,save};
  identity.append(caption,field);
  function preview(reset){
    $('file-title').textContent=reset?'AGENTS.md 默认版':'本机 AGENTS.md';
    $('stage-file').hidden=!reset;
    $('file-preview').showModal();
  }
  $('cancel-file').onclick=()=>$('file-preview').close();
  $('stage-file').onclick=()=>{$('file-preview').close();file=true;update()};
  const restore=button('恢复默认版',()=>{if(file){file=false;update()}else preview(true)});
  more.append(el('strong','AGENTS.md'),state,button('查看',()=>preview(false)),restore);
  const text=el('div');text.append(el('strong','后台运行'),el('p','关闭窗口会收回托盘，退出代理会中断任务。'));
  running.append(text,button('退出代理',()=>leaveSettings(hideDemo)));
  const actions=el('footer',undefined,'actions');
  actions.append(el('small','Rewire v0.9.8'),marker,button('返回会话',()=>leaveSettings(()=>$('draft').focus())),submit);
  content.append(identity,more,running,result,actions);
  $('preferences').replaceChildren(content);update();
}
$('settings').onclick=()=>{if(!settings)local=null;settings=true;drawer(false);draw();$('agent-name').focus()};
$('scenario').onchange=e=>{
  const s=e.target.value;homonym=s==='same';
  groups[selected.group].offline=s==='offline';
  if(s==='offline'){wake();draw();return}
  if(s==='normal'&&!selected.turns.length)selected=threads.find(t=>t.group===selected.group&&t.turns.length)||selected;
  if(s==='empty'){
    let blank=threads.find(t=>!groups[t.group].offline&&t.turns.length===0&&!t.draft&&t.state==='normal');
    if(!blank){blank=example('empty'+nextId,1,'新会话-'+nextId++);threads.push(blank)}
    selected=blank;
  } else {
    const t=selected;
    if(t.turns.at(-1)?.[1]===null)t.turns.at(-1)[1]='模拟任务已完成。';
    t.state=homonym?'normal':s;
    if(s==='failed'&&!t.draft)t.draft='保留的草稿';
  }
  wake();draw();
};
$('show-rail').onclick=()=>drawer(true);$('hide-rail').onclick=$('shade').onclick=()=>{drawer(false);$('show-rail').focus()};
narrow.onchange=()=>drawer(false);
window.addEventListener('keydown',e=>{if(e.key==='Escape'&&frame.classList.contains('open')&&!$('create').open)$('hide-rail').click()});
const draftWidth = new ResizeObserver(([entry])=>{
  if(entry.contentRect.width>0 && entry.contentRect.width!==lastWidth){
    lastWidth=entry.contentRect.width;
    resize();
  }
});
let lastWidth=0;
draftWidth.observe($('draft'));
function wake(){frame.hidden=false;$('wake').hidden=true;drawer(false);resize()}
$('wake').onclick=wake;
function hideDemo(){frame.hidden=true;$('wake').hidden=false;$('wake').focus()}
$('close-win').onclick=()=>leaveSettings(hideDemo);
$('min-win').onclick=hideDemo;
$('max-win').onclick=()=>{
  const wide=$('demo').classList.toggle('full');
  $('max-win').replaceChildren(icon(wide?'window-restore':'window-maximize'));
  $('max-win').setAttribute('aria-label',wide?'还原':'最大化');resize()
};
document.querySelector('.caption').ondblclick=e=>{if(e.target.classList.contains('caption'))$('max-win').click()};
$('reset-demo').onclick=()=>leaveSettings(reset);
for(const b of document.querySelectorAll('[data-page]'))b.onclick=()=>{
  for(const n of document.querySelectorAll('[data-page]')){
    n.setAttribute('aria-pressed',String(n===b));$(n.dataset.page).hidden=n!==b;
  }
  $('tools').hidden=b.dataset.page!=='demo';window.scrollTo(0,0);
  if(b.dataset.page==='demo')resize();
};
for(const key of ['before','after'])$(key).onclick=()=>{
  const before=key==='before';
  $('before').setAttribute('aria-pressed',String(before));$('after').setAttribute('aria-pressed',String(!before));
  $('proof').classList.toggle('historical',before);
  $('proof').src=before?'preview/current.png':'preview/proposed.png';
  $('proof').alt=before?'旧版 0.7.1 原生窗口':'紧凑版 0.9.8 原生窗口';
  $('explain').textContent=before?'8 轮短问答中完整可见 3 轮。消息区高 419 像素，单行草稿仍占 124 像素。':'8 轮短问答中完整可见 5 轮。消息区高 500 像素，单行输入框高 84 像素。';
};
const token=k=>getComputedStyle(document.documentElement).getPropertyValue('--rw-'+k).trim();
for(const [k,label] of Object.entries({canvas:'画布',rail:'侧栏',selected:'选中',quiet:'辅助文字',primary:'正文与主操作',error:'错误'})){
  const cell=el('div',label,'swatch'),value=token('color-'+k);
  cell.style.setProperty('--sample',value);cell.append(el('code',value));$('palette').append(cell)
}
for(const [label,desc] of [
 ['文字层级',['note','ui','body','title'].map((k,i)=>['说明','导航','正文','标题'][i]+' '+token('type-'+k)+' / '+token('leading-'+k)).join('　')],
 ['字重', '正文、按钮和菜单 '+token('weight-body')+'，标题、分组和当前项 '+token('weight-title')+'。正文保留原行距，用底色标出当前会话。'],
 ['留白','以 '+token('space-xs')+' 为基准，组内 '+token('space-sm')+'，同一轮问答 '+token('chat-pair-gap')+'，对话轮次之间 '+token('chat-turn-gap')+'。'],
 ['聊天布局','侧栏 '+token('chat-sidebar')+'，正文和输入框最大宽度 '+token('chat-column')+'。输入框初始 '+token('chat-composer-min')+'，长文增高后内部滚动。'],
 ['控件','会话行高 '+token('chat-nav-height')+'，圆角 '+token('radius-row')+'。键盘焦点环 '+token('control-ring')+'。']
])$('metrics').append(el('dt',label),el('dd',desc));

const defaults = {model:'6.3 Astra', effort:'High', fast:false};
const models=['6.3 Astra','6.2 Astra','6.2 Sol','6.1 Terra','6.1 Sol','6 Astra','6 Sol','6 Luna','5.6 Luna'];
const levels=['Low','Medium','High','XHigh','Max','Ultra','Persistent'];
const picker=$('picker'), trigger=$('profile');
let editing;
function refreshProfile(){
  const {model,effort,fast}=selected.profile;
  const speed=el('span',fast?'Fast 开':'Fast 关','speed');
  speed.classList.toggle('on',fast);
  trigger.replaceChildren(el('strong',model),el('span',effort,'effort'),speed,icon('chevron-down'));
  trigger.setAttribute('aria-label','会话设置，GPT-'+model+'，'+effort+'，Fast '+(fast?'开':'关'));
  trigger.disabled=groups[selected.group].offline;
}
function renderOptions(which){
  const i=models.indexOf(editing.model);
  const efforts=levels.slice(0,i===0?7:i<7?6:5);
  if(!efforts.includes(editing.effort))editing.effort=defaults.effort;
  $('overview').hidden=!!which;
  $('choices').hidden=!which;
  $('show-model').querySelector('span').textContent='GPT-'+editing.model;
  $('show-effort').querySelector('span').textContent=editing.effort;
  $('fast').setAttribute('aria-checked',String(editing.fast));
  if(which){
    const values=which==='model'?models:efforts;
    $('pick-back').querySelector('strong').textContent=which==='model'?'模型':'思考强度';
    $('pick-back').querySelector('small').textContent=values.length;
    const back=()=>{renderOptions();$('show-'+which).focus({preventScroll:true})};
    $('pick-back').onclick=back;
    $('pick-list').replaceChildren(...values.map(value=>{
      const b=button((which==='model'?'GPT-':'')+value,()=>{editing[which]=value;back()});
      b.setAttribute('aria-pressed',String(editing[which]===value));
      if(editing[which]===value)b.append(icon('check'));
      return b;
    }));
  }
  fitOptions();
  if(which)$('pick-list').querySelector('[aria-pressed=true]').focus();
}
function fitOptions(){
  if(!picker.open)return;
  const field=$('compose').getBoundingClientRect();
  const room=field.top-$('heading').getBoundingClientRect().bottom-16;
  const height=Math.min($('overview').hidden?223:155,Math.max(130,room));
  picker.style.height=height+'px';
  picker.style.left=Math.max(10,field.right-picker.offsetWidth)+'px';
  picker.style.top=Math.max(8,field.top-height-8)+'px';
}
trigger.onclick=()=>{
  dismissTip();editing={...selected.profile};
  trigger.setAttribute('aria-expanded','true');
  picker.showModal();renderOptions();
  $('show-model').focus({preventScroll:true});
};
$('show-model').onclick=()=>renderOptions('model');
$('show-effort').onclick=()=>renderOptions('effort');
$('fast').onclick=()=>{editing.fast=!editing.fast;renderOptions()};
$('defaults').onclick=()=>{dismissTip();editing={...defaults};renderOptions()};
$('dismiss').onclick=()=>picker.close();
$('save').onclick=()=>{selected.profile=editing;refreshProfile();picker.close()};
picker.onclose=()=>{trigger.setAttribute('aria-expanded','false');editing=null};
picker.onclick=e=>{
  if(e.target!==picker)return;
  const r=picker.getBoundingClientRect();
  if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)picker.close();
};
window.addEventListener('resize',fitOptions);
function fold(on){
  frame.classList.toggle('folded',on);
  const ctrl=$('toggle-rail');
  ctrl.dataset.tip=on?'展开侧边栏':'收起侧边栏';
  ctrl.setAttribute('aria-label',ctrl.dataset.tip);
  ctrl.setAttribute('aria-expanded',String(!on));
  ctrl.replaceChildren(icon(on?'expand-sidebar':'collapse-sidebar'));
  resize();
}
$('toggle-rail').onclick=()=>fold(!frame.classList.contains('folded'));
const tip=$('tip');
let timer;
function dismissTip(){clearTimeout(timer);tip.hidden=true}
function showTip(e){
  const t=e.target.closest('[data-tip]');
  if(!t||t.contains(e.relatedTarget))return;
  dismissTip();
  timer=setTimeout(()=>{
    if(!t.isConnected||(picker.open&&!picker.contains(t))||!t.getClientRects().length)return;
    (picker.contains(t)?picker:document.body).append(tip);
    const box=t.getBoundingClientRect(),form=t.closest('#compose');
    tip.textContent=t.dataset.tip;
    tip.hidden=false;
    const right=t.id==='defaults'||t.getAttribute('aria-label')==='添加附件';
    const left=t===trigger && box.left>tip.offsetWidth+12;
    const x=right?box.right+6:left?box.left-tip.offsetWidth-6:box.left+(box.width-tip.offsetWidth)/2;
    const y=right||left?box.top:form?box.top-6-tip.offsetHeight:box.bottom+6;
    tip.style.left=Math.max(8,Math.min(x,innerWidth-tip.offsetWidth-8))+'px';
    tip.style.top=Math.max(8,Math.min(y,innerHeight-tip.offsetHeight-8))+'px';
  },420);
}
document.addEventListener('pointerover',showTip);
document.addEventListener('pointerout',e=>{if(!e.target.closest('[data-tip]')?.contains(e.relatedTarget))dismissTip()});
document.addEventListener('focusin',e=>{if(e.target.matches(':focus-visible'))showTip(e)});
for(const event of ['focusout','pointerdown','keydown','scroll','resize'])window.addEventListener(event,dismissTip,true);
// The preview reuses the existing actions, including the dirty-settings guard.
const bar=$('app-menu'), popup=$('menu-panel'), tabs=[...bar.querySelectorAll(':scope > button')];
let opened=null;
function dismissMenu(restore=false){
  if(!opened)return;
  const tab=opened;
  opened=null;
  tab.setAttribute('aria-expanded','false');
  popup.hidden=true;
  popup.replaceChildren();
  if(restore)tab.focus();
}
function menuCommand(title,glyph,run,disabled=false){
  const b=button(title,()=>{dismissMenu(true);run()});
  b.prepend(icon(glyph));
  b.setAttribute('role','menuitem');
  b.disabled=disabled;
  popup.append(b);
}
function openMenu(tab){
  dismissTip();
  dismissMenu();
  opened=tab;
  tab.setAttribute('aria-expanded','true');
  popup.setAttribute('role',tab.getAttribute('aria-haspopup'));
  popup.setAttribute('aria-labelledby',tab.id);
  popup.style.left=tab.offsetLeft+'px';
  if(tab.id==='menu-session'){
    menuCommand('新建本机会话','add',()=>leaveSettings(()=>{fold(false);create()}));
    menuCommand('开启新上下文','context',startContext,!canStartContext(selected));
    menuCommand('模型与思考强度','model',()=>trigger.click(),settings||trigger.disabled);
  }else if(tab.id==='menu-view'){
    menuCommand($('toggle-rail').dataset.tip,frame.classList.contains('folded')?'expand-sidebar':'collapse-sidebar',()=>$('toggle-rail').click());
    if(settings)menuCommand('返回会话','arrow-left',()=>leaveSettings(()=>$('draft').focus()));
    else menuCommand('本机设置','settings',()=>$('settings').click());
  }else{
    for(const [hint,key] of [['Rewire','v0.9.8'],['发送消息','Enter'],['插入换行','Shift + Enter'],['关闭菜单','Esc']]){
      const row=el('div',hint);row.append(el('small',key));popup.append(row);
    }
  }
  popup.hidden=false;
  (popup.querySelector('button:enabled')||popup).focus();
}
for(const tab of tabs)tab.onclick=()=>opened===tab?dismissMenu(true):openMenu(tab);
bar.addEventListener('keydown',e=>{
  if(e.isComposing||e.altKey||e.ctrlKey||e.metaKey||e.shiftKey)return;
  const index=tabs.indexOf(opened||e.target);
  if(index<0)return;
  if(e.key==='ArrowLeft'||e.key==='ArrowRight'){
    const tab=tabs[(index+(e.key==='ArrowRight'?1:-1)+tabs.length)%tabs.length];
    opened?openMenu(tab):tab.focus();
  }else if(e.key==='Escape'&&opened)dismissMenu(true);
  else if(e.key==='Tab'){dismissMenu(true);return}
  else if(e.key==='ArrowUp'||e.key==='ArrowDown'){
    if(!opened)openMenu(tabs[index]);
    else{
      const buttons=[...popup.querySelectorAll('button:enabled')];
      const i=buttons.indexOf(document.activeElement);
      if(buttons.length)buttons[(i+(e.key==='ArrowDown'?1:-1)+buttons.length)%buttons.length].focus();
    }
  }else return;
  e.preventDefault();
});
document.addEventListener('pointerdown',event=>{if(!bar.contains(event.target))dismissMenu()},true);
document.addEventListener('focusin',event=>{if(!bar.contains(event.target))dismissMenu()});
narrow.addEventListener('change',()=>dismissMenu());
reset();
