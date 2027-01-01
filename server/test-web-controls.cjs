// Use the exact markup and code that Pharo serves. No access to an agent or model.
const fs=require("node:fs"),path=require("node:path"),assert=require("node:assert/strict");
const {JSDOM}=require("jsdom");
const source=fs.readFileSync(path.join(__dirname,"src/Rewire-Home/RwHomePage.class.st"),"utf8").replaceAll("\r\n","\n");
const embedded=name=>source.split("RwHomePage class >> "+name+" [\n    ^ '")[1].split("'\n]\n\n{ #category")[0].replaceAll("''","'");
const fixture=async narrow=>{
  const dom=new JSDOM(embedded("chatLayout"),{url:"https://example.invalid/",runScripts:"outside-only",pretendToBeVisual:true});
  const w=dom.window,d=w.document,$=id=>d.getElementById(id);
  const post=[],errors=[];
  w.addEventListener("error",e=>errors.push(e.error));
  w.matchMedia=query=>({matches:narrow&&query.includes("739px"),addEventListener(){}});
  if(narrow)Object.defineProperty(w.navigator,"userAgent",{value:"iPhone Mobile"});
  w.HTMLDialogElement.prototype.showModal=function(){this.open=true};
  w.HTMLDialogElement.prototype.close=function(){this.open=false};
  const entry=(token,name)=>({id:"node_"+token.repeat(56),name,icon:"chat",main:token==="a",online:true,appearanceVersion:0});
  const sessions=[{...entry("a","会话 01"),busy:true,pinBinding:"main-v1",archiveBinding:"main-a1"},
    {...entry("b","会话 02"),pinBinding:"pin-v1",archiveBinding:"other-a1"}];
  const group={agent:"工作电脑",ready:true,local:true,sessions,createBinding:"current"};
  const current={model:"gpt-6.3-astra",effort:"high",fast:false};
  const execution={current,serial:2,options:[{id:current.model,efforts:["high","low"],fast:false},{id:"gpt-6.2-sol",efforts:["high","xhigh"],fast:true}]};
  const call={at:Math.floor(Date.now()/1000)-70,state:"running",source:"网页对话",summary:"一条请求",id:"first",selector:"replyTo:"};
  const control={version:"v1",supported:true,online:true,paused:false,busy:true,currentCall:call,waitingCalls:[{...call,id:"second"}]};
  let writable=true,hold=null,epoch=0;
  const binding=id=>"binding/"+id+(epoch?"/e"+epoch:"");
  const turns=new Map();
  w.fetch=async(url,init)=>{
    assert.equal(url,"/node/sessions");assert.equal(init.headers["X-Rewire-View"],"chat-controls-v1");
    const id=init.headers["X-Rewire-Session"];
    const packet=init.body&&JSON.parse(init.body);
    if(packet?.op==="web-journal"){
      assert.ok(writable&&!narrow);
      const projection=packet.projection==="activity"?{projection:"activity",more:false}:{};
      return {ok:true,json:async()=>({id,ok:true,rows:[],...projection})};
    }
    if(packet){
      post.push(packet);
      assert.equal(packet.binding,binding(id));
      if(packet.request){
        assert.deepEqual(Object.keys(packet).sort(),["binding","request","text"]);
        turns.set(id,[{id:packet.request,request:packet.request,state:"completed",
          question:packet.text,answer:"收到",at:call.at,answeredAt:call.at+1}]);
      }
      if(packet.op==="configure"){
        assert.equal(packet.serial,execution.serial++);
        if(execution.current.executor!==packet.settings.executor)epoch++;
        execution.current=packet.settings;
      }else if(["pause","resume"].includes(packet.op)){
        control.paused=packet.op==="pause";control.version+="x";call.state=control.paused?"suspended":"running";
      }
    }
    const view=id?{id,execution,control,binding:binding(id),revision:"v",stored:true,turns:turns.get(id)||[],canStartContext:true,
      contextUsage:{used:24499,window:258400}}:null;
    const data=structuredClone({groups:[group],view});
    if(hold){const latch=hold;hold=null;await latch}
    return {ok:true,headers:{get:key=>key==="X-Rewire-Access"?(writable?"write":"read"):"lan"},json:async()=>data};
  };
  const tick=()=>new Promise(resolve=>setImmediate(resolve));
  const refresh=async()=>{w.dispatchEvent(new w.Event("online"));await tick()};
  const key=(target,k)=>target.dispatchEvent(new w.KeyboardEvent("keydown",{key:k,bubbles:true,cancelable:true}));
  const click=id=>$(id).click();
  function checkGlyph(selector,key){
    const node=d.querySelector(selector+" svg use");
    assert.equal(node?.getAttribute("href"),"#rw-"+key,selector);
    assert.ok($("rw-"+key)?.querySelector("path"),key);
    assert.equal(node.parentElement.getAttribute("aria-hidden"),"true");
  }
  try{
    w.eval(embedded("chatScript"));await tick();
    assert.deepEqual(errors,[]);
    assert.equal($("room-title").textContent,"会话 01");
    assert.equal($("room-sub").textContent,"工作电脑");
    assert.equal($("presence").textContent,"处理中");
    assert.equal($("percent").textContent,"9.5%");
    assert.equal($("used-count").textContent,"24,499");
    assert.equal($("model-title").textContent,"6.3 Astra");
    const statusId="phone-processing";
    assert.equal($(statusId).hidden,false);
    click("show-calls");assert.equal($("call-count").textContent,"1");
    if(!narrow){
      assert.deepEqual(Array.from($("call-queue").querySelectorAll("[role=tab]"),b=>b.id),
        ["journal-activity","journal-all","journal-queue"]);
      assert.equal($("journal-activity").getAttribute("aria-selected"),"true");
      assert.equal($("queue-rows").hidden,true);
      click("journal-queue");
    }
    assert.equal($("queue-rows").hidden,false);
    assert.equal($("queue-rows").children.length,2);
    assert.match($("queue-rows").textContent,/排队 1.*second/);
    key($("show-calls"),"Escape");assert.equal($("call-queue").hidden,true);
    click("toggle-pause");await tick();assert.equal($("presence").textContent,"已暂停 · 待续");
    click("toggle-pause");await tick();assert.deepEqual(post.map(p=>p.op),["pause","resume"]);
    $("question").value="留在会话一";$("question").dispatchEvent(new w.Event("input"));
    click("usage");assert.equal($("new-context").disabled,true);
    click("model");assert.equal($("usage-panel").hidden,true);assert.equal($("switch-fast").disabled,true);
    assert.equal(d.querySelector("#model-panel .option-note").textContent,"模型设置将在下次调用时生效");
    checkGlyph("#executors","executor");checkGlyph("#models","model");checkGlyph("#efforts","effort");
    checkGlyph("#switch-fast","fast");checkGlyph("#reset-options","reset");
    checkGlyph("#"+statusId,"spinner");checkGlyph("#send","send");
    checkGlyph("#appearance-upload","upload");checkGlyph("#picker-close","close");
    click("models");checkGlyph("#back-options","chevron-left");checkGlyph("#option-0","check");
    click("option-1");click("efforts");click("option-1");click("switch-fast");
    click("save-options");await tick();
    assert.deepEqual(post.at(-1).settings,{model:"gpt-6.2-sol",effort:"xhigh",fast:true});
    assert.equal($("fast").textContent,"Fast 开");
    click("model");click("reset-options");key($("model-panel"),"Escape");
    assert.equal($("fast").textContent,"Fast 开");assert.equal(post.length,3);
    click("model");execution.serial++;await refresh();
    assert.equal($("model-panel").hidden,true);assert.equal(post.length,3);
    control.busy=false;control.currentCall=null;control.waitingCalls=[];await refresh();
    assert.equal($("presence").textContent,"空闲");
    click("usage");click("new-context");assert.equal($("context-dialog").open,true);click("context-cancel");
    assert.equal(d.querySelector("#caption details,#session-tools,#view-tools,#help-tools"),null);
    const toggle=$(narrow?"phone-session":"picker-open");
    assert.equal($("picker-open").hidden,narrow);
    assert.equal(toggle.getAttribute("aria-controls"),narrow?"phone-picker":"picker");
    assert.equal(toggle.getAttribute("aria-expanded"),String(!narrow));
    assert.equal(toggle.getAttribute("aria-label"),narrow?"会话 01，切换会话":"收起侧边栏");
    if(!narrow)checkGlyph("#picker-open","collapse-sidebar");
    toggle.click();
    assert.equal($("session").classList.contains("choosing"),false);
    assert.equal($("phone-picker").open,narrow);
    assert.equal($("session").classList.contains("collapsed"),!narrow);
    assert.equal(toggle.getAttribute("aria-expanded"),String(narrow));
    if(!narrow)assert.equal(toggle.getAttribute("aria-label"),"展开侧边栏");
    assert.equal($("session-list").querySelectorAll(".session-more").length,narrow?2:1);
    if(narrow){
      assert.ok($("phone-picker").contains($("session-list"))&&$("session-actions").contains($("archive-menu")));
      d.querySelector(".session-more").click();
      assert.ok($("session-actions").open&&!$("pin-action").hidden&&$("archive-action").hidden);
      assert.ok($("archive-hint").hidden&&!$("pin-action").disabled);
      click("session-actions-close");
      assert.ok($("phone-picker").open&&!$("session-actions").open);
    }
    else checkGlyph("#picker-open","expand-sidebar");
    click(narrow?"picker-close":"picker-open");
    assert.equal(toggle.getAttribute("aria-expanded"),String(!narrow));
    if(narrow){
      assert.equal($("phone-picker").open,false);
      assert.equal(d.activeElement,toggle);
    }
    const input=$("question"),type=value=>{input.value=value;input.dispatchEvent(new w.Event("input"))};
    input.setSelectionRange(1,3,"backward");
    let done;hold=new Promise(r=>done=r);await refresh();
    d.querySelectorAll(".session-item")[1].click();await tick();done();await tick();
    assert.equal($("room-title").textContent,"会话 02");assert.equal($("question").value,"");
    assert.equal(d.querySelector(".session-item .draft-flag").textContent,"草稿");
    type(" 第二条\n🙂");
    input.setSelectionRange(2,2);
    d.querySelectorAll(".session-item")[0].click();await tick();assert.equal($("question").value,"留在会话一");
    assert.deepEqual([input.selectionStart,input.selectionEnd,input.selectionDirection],[1,3,"backward"]);
    d.querySelectorAll(".session-item")[1].click();await tick();
    assert.equal(input.value," 第二条\n🙂");assert.equal(input.selectionStart,2);
    hold=new Promise(r=>done=r);click("send");await tick();
    type("");type(" 第二条\n🙂");
    d.querySelectorAll(".session-item")[0].click();await tick();done();await tick();
    assert.equal(input.value,"留在会话一");
    d.querySelectorAll(".session-item")[1].click();await tick();
    assert.equal(input.value," 第二条\n🙂");
    click("send");await tick();assert.equal(input.value,"");
    d.querySelectorAll(".session-item")[0].click();await tick();
    assert.equal(input.value,"留在会话一");assert.equal(d.querySelector(".draft-flag"),null);
    assert.equal(post.length,5);
    assert.equal(post[3].text," 第二条\n🙂");assert.notEqual(post[3].request,post[4].request);
    const hostMenu=()=>d.querySelector(".host-more").click();
    const create=d.querySelector('#group-menu [data-command="session"]');
    hostMenu();create.click();
    assert.equal($("appearance-name").value,"会话 03");
    assert.equal($("appearance-save").disabled,false);
    group.createBinding="reconnected";await refresh();
    assert.equal($("appearance-save").disabled,true);
    click("appearance-cancel");
    group.ready=false;await refresh();hostMenu();assert.equal(create.disabled,true);
    hostMenu();
    group.ready=true;await refresh();hostMenu();create.click();
    writable=false;await refresh();
    assert.equal($("appearance-save").disabled,true);
    click("appearance-close");
    click("show-calls");
    assert.equal($("call-queue").querySelectorAll("[role=tab]").length,0);
    assert.equal($("show-journal").hidden,true);
    assert.equal($("queue-rows").hidden,false);
    click("hide-calls");
    hostMenu();
    assert.deepEqual([...$("group-menu").querySelectorAll("button:not([hidden])")].map(b=>b.dataset.command),["host-status"]);
    hostMenu();
    writable=false;await refresh();click("model");
    assert.equal(d.querySelector(".session-more"),null);
    assert.equal($("save-options"),null);assert.equal($("models").disabled,true);
    assert.equal($("send").disabled,true);assert.equal($("toggle-pause").disabled,true);
    assert.equal(post.length,5);assert.deepEqual(errors,[]);
    click("cancel-options");writable=true;
    execution.options.push({executor:"pi",id:"vendor/alpha",efforts:["off","high"],fast:false},
      {executor:"pi",id:"openrouter/auto-beta",efforts:["off"],fast:false});
    await refresh();click("model");click("executors");
    assert.equal($("option-1").textContent,"Pi");click("option-1");
    if(!narrow){
      assert.equal($("back-options").textContent,"厂商");
      assert.equal($("option-0").textContent,"路由");click("option-0");
      assert.equal($("option-0"),null);
      click("back-options");click("option-1");
      assert.equal($("option-0").textContent,"alpha");
      assert.equal($("option-1"),null);
      click("back-options");click("option-0");
    }
    assert.equal($("back-options").textContent,"模型");
    assert.equal($("option-1").textContent,"auto-beta");
    const search=$("model-search");search.value="BETA";search.dispatchEvent(new w.Event("input"));
    assert.equal($("option-0"),null);click("option-1");
    assert.equal($("executors").title,"Pi");assert.equal($("models").title,"auto-beta");
    assert.equal(d.querySelector(".option-note"),null);
    assert.equal($("switch-fast"),null);assert.equal($("save-options").textContent,"切换");
    click("save-options");await tick();
    assert.deepEqual(post.at(-1).settings,{executor:"pi",model:"openrouter/auto-beta",effort:"off",fast:false});
    assert.equal($("model-title").textContent,"auto-beta");
    assert.equal($("effort").textContent,"Off");
    if(narrow){
      assert.equal($("phone-model-name").textContent,"auto-beta");
      assert.equal($("phone-effort").textContent,"Off");
    }
    assert.match($("model").dataset.tip,/^Pi，模型 /);
    assert.doesNotMatch($("model").dataset.tip,/openrouter/i);
    assert.ok($("fast").hidden&&$("fast-divider").hidden);
    assert.equal(input.value,"留在会话一");
    control.busy=true;await refresh();click("model");
    assert.equal($("executors").disabled,true);assert.equal($("reset-options").disabled,true);
    assert.equal(d.querySelector("#model-panel .option-note").textContent,"空闲后可切换执行器，设置下轮生效");
    control.busy=false;await refresh();click("reset-options");click("save-options");await tick();
    assert.ok(!$("fast").hidden&&!$("fast-divider").hidden);assert.equal($("fast").textContent,"Fast 关");
    assert.equal(epoch,2);assert.deepEqual(post.at(-1).settings,current);assert.deepEqual(errors,[]);
    const oc="openrouter/z-ai/glm-5.3:free";
    execution.options.push({executor:"opencode",id:oc,efforts:["default","low"],fast:false});
    await refresh();click("model");click("executors");
    assert.equal($("option-2").textContent,"OpenCode");click("option-2");
    if(!narrow){assert.equal($("back-options").textContent,"厂商");click("option-0")}
    assert.equal($("option-0").textContent,narrow?oc:"z-ai/glm-5.3:free");click("option-0");
    assert.equal($("executors").title,"OpenCode");assert.equal($("models").title,oc);
    assert.equal($("efforts").title,"默认");assert.equal($("switch-fast"),null);
    click("save-options");await tick();
    assert.deepEqual(post.at(-1).settings,{executor:"opencode",model:oc,effort:"default",fast:false});
    assert.equal($("model-title").textContent,"glm-5.3:free");
    assert.match($("model").dataset.tip,/^OpenCode，模型 openrouter\/z-ai/);
    assert.equal(epoch,3);assert.deepEqual(errors,[]);
  }finally{w.close()}
};
(async()=>{await fixture(false);await fixture(true);console.log("PASS desktop and mobile chat controls, queue, sidebar, capability changes, draft isolation, late poll and read-only mode")})().catch(e=>{console.error(e);process.exitCode=1});
