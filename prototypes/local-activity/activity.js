// Synthetic events for a local-only desktop review. No network, storage or real agent calls.
const makeEvent=(glyph,title,ms,attrs={})=>({glyph,title,ms,...attrs});
const fixtureReads=Array.from({length:120},(_,i)=>makeEvent('file',
  '读取演示记录 · '+(i%2?'笔记本':'办公室')+' / 开发 · 第 '+(Math.floor(i/2)+1)+' 轮',80+((i*17)%8)*20,{batch:'reads'}));
const checkpoints=[
  makeEvent('model','调用 rewire_eval 获取任务',1100,{live:'正在获取本机任务'}),
  makeEvent('plan','确认检查范围',2100,{live:'正在整理检查步骤'}),
  makeEvent('search','查找同名会话的运行记录',3500,{live:'正在查找运行记录'}),
  makeEvent('chat','两个「开发」会话各有 60 轮记录。我会按会话编号配对，再检查草稿的去向。',600,{note:true,live:'正在确认两组记录'}),
  ...fixtureReads,
  makeEvent('shell','检查会话编号',6200,{live:'正在检查会话编号'}),
  makeEvent('shell','比对两台代理的草稿',18400,{live:'正在比对两台代理的草稿'}),
  makeEvent('shell','复核切换前后的草稿',4800,{live:'正在复核切换前后的草稿'}),
  makeEvent('chat','整理检查结果',2400,{live:'正在整理检查结果'})
];
const scenes={
  run:{pos:126},
  done:{pos:128,answer:'120 份记录全部核对完了。两台代理各有 60 轮，切换后草稿都回到了原会话，没有串到另一台代理。'},
  fail:{pos:126,answer:'检查没有完成。笔记本的第 48 轮记录缺少切换后的草稿，无法判断这一轮是否恢复正确。请补齐这份记录后再核对。'}
};
const sampleQuestion='帮我核对这 120 份记录，看看切换后草稿有没有串到另一个「开发」里。';
const dialogStart=()=>[
  ['两台电脑都有一个叫「开发」的会话，怎么区分？','看侧栏里的代理名。办公室是本机，笔记本是另一台电脑。两个会话各自保留草稿。'],
  ['能用昨天的切换测试来验证吗？','可以。两边各留了 60 轮测试记录，能按会话编号对比每次切换前后的草稿。']
];
const sceneButtons=[...document.querySelectorAll('[data-scene]')];
const replay=$('replay');

let review,remote,player=null,step=0;
const frames=[1,2,3,4,11,43,87,124,125,126,127,128];
const duration=ms=>ms>=60000?Math.floor(ms/60000)+' 分 '+Math.floor(ms%60000/1000)+' 秒':(ms<1000?(ms/1000).toFixed(2):+(ms/1000).toFixed(1))+' 秒';
const sum=rows=>rows.reduce((n,e)=>n+e.ms,0);
const localThread=t=>groups[t.group]?.local===true;
function events(scene,pos=scenes[scene].pos){
  const list=checkpoints.slice(0,pos);
  const last=list.at(-1);
  if(scene==='run'){
    list[pos-1]={...last,now:true,ms:Math.round(last.ms*.6),title:last.live||last.title};
  }else if(scene==='fail'){
    list[pos-1]=makeEvent('warn','比对失败 · 笔记本第 48 轮缺少草稿',7500,{bad:true});
  }
  return list;
}
// Activity is attached to a local turn, never keyed by agent or chat name.
function fixture(scene,pos){
  const t=review;
  const pair=t.turns[2], prev=pair.activity;
  pair[1]=scenes[scene].answer||null;
  pair.activity={owner:t.id,rows:events(scene,pos),scene,open:prev?.open||false,
    expanded:prev?.expanded||new Set(),scroll:prev?.scroll??null};
  t.state=scene==='run'?'busy':'normal';
  t.scene=scene;
}
function reset(){
  stopReplay();
  fold(false);pendingTimers.forEach(clearTimeout);pendingTimers=[];
  groups=[{name:'办公室',local:true},{name:'笔记本',local:false}];
  const exampleTurns=()=>[...dialogStart(),[sampleQuestion,null]];
  review=example('local-dev',0,'开发',exampleTurns());
  remote=example('remote-dev',1,'开发',[['能看到办公室的会话吗？','可以在侧栏切换过去。你现在选中的是笔记本上的「开发」。'],['帮我整理一下昨天的测试记录。',null]],'','busy');
  remote.scene='remote';
  threads=[
    example('local-main',0,'主会话',[['有几份测试记录？','共 120 份。两台代理各有 60 份。']]),
    review,
    example('other-main',1,'主会话',[['测试记录放在哪？','在笔记本的工作目录里，文件夹名叫「切换测试」。']]),
    remote
  ];
  nextId=10;homonym=false;settings=false;local=null;selected=review;
  fixture('run');
  $('demo').classList.remove('full');$('max-win').replaceChildren(icon('window-maximize'));
  $('max-win').setAttribute('aria-label','最大化');wake();draw();
}
function visibleRows(track){
  const out=[];
  for(let i=0;i<track.rows.length;){
    const a=track.rows[i];let j=i+1;
    while(a.batch&&!a.bad&&!a.now&&j<track.rows.length){
      const b=track.rows[j];
      if(b.batch!==a.batch||b.bad||b.now)break;
      j++;
    }
    if(j-i<2)out.push(a);
    else{
      const key=a.batch+'-'+i;
      const chunk=track.rows.slice(i,j);
      out.push(makeEvent('file','读取 '+chunk.length+' 份测试记录',sum(chunk),{key}));
      if(track.expanded.has(key))out.push(...chunk.map(row=>({...row,child:true})));
    }
    i=j;
  }
  return out;
}
let panelId=0;
function mountActivity(t,track,holder,history){
  if(!track||!localThread(t)||track.owner!==t.id||t!==selected||settings)return;
  const running=track.scene==='run',failed=track.scene==='fail';
  const widget=el('section',undefined,'activity'+(running?'':' past'));
  const toggle=el('button',undefined,'summary'+(failed?' bad':''));
  const panel=el('div',undefined,'events'),feed=el('div',undefined,'feed');
  const latest=button('回到最新',()=>{follow();toggle.focus({preventScroll:true})});
  latest.className='latest';latest.prepend(icon('last'));latest.hidden=true;
  feed.tabIndex=0;feed.setAttribute('role','region');feed.setAttribute('aria-label','本轮活动明细');
  panel.id='activity-'+(++panelId);toggle.setAttribute('aria-controls',panel.id);
  const strip=el('div',undefined,'summary-wrap');
  strip.append(toggle,latest);panel.append(feed);
  widget.append(...(running?[panel,strip]:[strip,panel]));
  holder.hidden=false;holder.append(widget);
  const rows=track.rows,last=rows.at(-1);
  function summary(roll=false){
    const text=running?(track.open?'执行中':last.title):failed?'检查未完成':'已完成';
    const caption=el('span',text,'action'+(roll?' rolling':''));
    const arrow=icon('chevron-down');arrow.classList.add('arrow');
    toggle.replaceChildren(icon(failed?'warn':running?(track.open?'pulse':last.glyph):'check'),caption);
    if(running&&!track.open)toggle.append(icon('spinner'));
    const count=el('small',rows.length+' 项活动','count'),elapsed=el('small',duration(sum(rows)),'elapsed');
    elapsed.title='本轮总用时';
    toggle.append(count,elapsed,arrow);
    toggle.setAttribute('aria-expanded',String(track.open));
    toggle.setAttribute('aria-label',(track.open?'收起':'展开')+'本轮活动，'+text+'，'+count.textContent+'，用时 '+elapsed.textContent);
    widget.classList.toggle('open',track.open);
    panel.hidden=!track.open;
  }
  function follow(){feed.scrollTop=feed.scrollHeight;track.scroll=null;latest.hidden=true}
  function position(){
    if(!track.open||!feed.isConnected||!feed.clientHeight)return;
    const atEnd=feed.scrollHeight-feed.scrollTop-feed.clientHeight<5;
    track.scroll=atEnd?null:feed.scrollTop;
    latest.hidden=atEnd;
  }
  feed.addEventListener('scroll',position);
  function refresh(){
    const fragment=document.createDocumentFragment();
    for(const e of visibleRows(track)){
      const row=el(e.key?'button':'div',undefined,'event'+(e.now?' now':'')+(e.bad?' bad':''));
      if(e.child||e.note)row.dataset.level=e.child?'child':'note';
      row.append(icon(e.glyph),el('span',e.title,'action'));
      if(e.key){
        const more=icon('chevron-down');more.classList.add('arrow');row.append(more);
        row.dataset.batch=e.key;
        row.setAttribute('aria-expanded',String(track.expanded.has(e.key)));
        row.onclick=()=>{
          const offset=row.offsetTop-feed.scrollTop;
          if(track.expanded.has(e.key))track.expanded.delete(e.key);else track.expanded.add(e.key);
          refresh();
          const replacement=feed.querySelector('[data-batch="'+e.key+'"]');
          feed.scrollTop=replacement.offsetTop-offset;
          replacement.focus({preventScroll:true});position();
        };
      }
      if(e.now)row.append(icon('spinner'));
      row.append(el('small',duration(e.ms)));
      fragment.append(row);
    }
    feed.replaceChildren(fragment);
    if(track.scroll===null)follow();else{feed.scrollTop=track.scroll;position()}
  }
  function disclosure(expand){
    const bottom=history.scrollHeight-history.scrollTop-history.clientHeight<12;
    track.open=expand;summary();
    if(expand)refresh();else feed.replaceChildren();
    if(bottom)history.scrollTop=history.scrollHeight;
    else if(!running)widget.scrollIntoView({block:'nearest'});
    toggle.focus({preventScroll:true});
    if(expand)position();
  }
  toggle.onclick=()=>disclosure(!track.open);
  widget.onkeydown=e=>{
    if(e.key==='Escape'&&track.open){e.stopPropagation();disclosure(false)}
    if(e.key==='ArrowUp'&&e.target===toggle&&track.open){e.preventDefault();feed.focus({preventScroll:true})}
  };
  summary(running&&player!==null);
  if(track.open)refresh();
}
function clearPanel(){
  const host=$('live-activity');host.hidden=true;host.replaceChildren();
}
function syncScenes(){
  for(const b of sceneButtons)b.setAttribute('aria-pressed',String(!settings&&selected.scene===b.dataset.scene));
  const label=player!==null?'暂停回放':step?'继续回放':'回放过程';
  replay.replaceChildren(icon(player!==null?'pause':'play'),label);
}
function fitFeed(){
  const pane=$('pane').clientHeight;
  const room=pane-$('heading').offsetHeight-$('compose').offsetHeight-142;
  const h=Math.max(2,Math.min(5,Math.floor(room/28)))*28+1;
  $('pane').style.setProperty('--feed-max',h+'px');
}
function draw(){
  directory();syncScenes();clearPanel();
  const t=selected,log=$('messages');
  for(const id of ['messages','write'])$(id).hidden=settings;
  $('preferences').hidden=!settings;
  log.replaceChildren();
  if(settings){showSettings();return}
  $('target').replaceChildren(el('span',agent(t.group)),el('i','/'),el('strong',t.name));
  $('target').dataset.tip=full(t);
  $('draft').setAttribute('aria-label','发消息给 '+full(t));
  if($('draft').value!==t.draft)$('draft').value=t.draft;
  refreshProfile();status();resize();fitFeed();
  log.classList.toggle('empty',!t.turns.length);
  if(!t.turns.length){
    const e=el('div');e.append(el('h2','开始新对话'));log.append(e);
  }
  for(const turn of t.turns){
    const [q,a]=turn;
    const pair=el('div',undefined,'turn');pair.append(el('p',q,'mine'));log.append(pair);
    if(a!==null)pair.append(el('p',a));
    if(localThread(t)&&turn.activity){
      mountActivity(t,turn.activity,a===null?$('live-activity'):pair,log);
    }else if(a===null){
      const p=el('p',undefined,'pending');p.append(icon('spinner'),'正在处理…');pair.append(p);
    }
    if(turn[2])pair.append(el('div','新上下文从这里开始','context-after'));
  }
  log.scrollTop=log.scrollHeight;
}
// The timer only advances the fixture. It never reads, posts, or restores user data.
function stopReplay(){
  clearInterval(player);player=null;step=0;
}
function choose(scene){
  wake();drawer(false);
  if(scene==='remote'){selected=remote}
  else{
    stopReplay();
    selected=review;
    review.turns=review.turns.slice(0,3);
    review.turns[2].activity=null;
    fixture(scene);
  }
  draw();
}
for(const b of sceneButtons)b.onclick=()=>leaveSettings(()=>choose(b.dataset.scene));
function advance(){
  const pos=frames[step++],terminal=pos===checkpoints.length;
  const history=$('messages'),host=$('live-activity');
  const stick=history.scrollHeight-history.scrollTop-history.clientHeight<10;
  const y=history.scrollTop;
  const active=host.contains(document.activeElement)?document.activeElement:null;
  const focus=active?.dataset.batch?'[data-batch]':active?.matches('.feed')?'.feed':active?'.summary':null;
  fixture(terminal?'done':'run',pos);
  if(terminal)stopReplay();
  if(selected!==review||settings){if(terminal)directory();syncScenes();return}
  if(terminal){draw();if(!stick)history.scrollTop=y}
  else{
    clearPanel();
    mountActivity(review,review.turns[2].activity,host,history);
    if(stick)history.scrollTop=history.scrollHeight;
  }
  if(focus){
    const box=terminal?history.querySelector('.turn:last-child'):host;
    (box.querySelector(focus)||box.querySelector('.summary'))?.focus({preventScroll:true});
  }
}
replay.onclick=()=>leaveSettings(()=>{
  if(player!==null){clearInterval(player);player=null;syncScenes();return}
  if(!step){
    const keepOpen=selected===review&&review.turns[2].activity?.open;
    choose('run');
    review.turns[2].activity.open=keepOpen;
  }else{selected=review;drawer(false);wake();draw()}
  player=setInterval(advance,1550);syncScenes();
  if(!step)advance();
});
$('send').onclick=()=>{
  const t=selected;if(!canSend(t))return;
  const pair=[t.draft.trim(),null];
  t.scene=null;
  if(localThread(t)){
    pair.activity={owner:t.id,scene:'run',open:false,scroll:null,expanded:new Set(),
      rows:[makeEvent('pulse','正在演示本机处理过程',500,{now:true})]};
  }
  t.turns.push(pair);t.draft='';t.state='busy';draw();$('draft').focus();
  pendingTimers.push(setTimeout(()=>{
    if(!t.turns.includes(pair))return;
    pair[1]='这条消息只在预览里演示，没有发给代理。';
    if(pair.activity){
      pair.activity.rows=[makeEvent('pulse','接收模拟消息',220),makeEvent('chat','生成演示回复',1180)];
      pair.activity.scene='done';
    }
    t.state='normal';
    if(t===selected&&!settings)draw();else directory();
  },1400));
};
new ResizeObserver(fitFeed).observe($('compose'));
new ResizeObserver(fitFeed).observe($('pane'));
reset();
