// Offline phone and desktop tests. The fixture deliberately reports local=true for the first host.
const assert=require("node:assert/strict"),path=require("node:path");
const pw=require("playwright-core");
const {html,fixture}=require("./test-web-phone.cjs");

function progressFixture(){
  const normal=window.fetch;
  const control=sample.control,call=control.currentCall;
  call.canCancel=true;
  control.waitingCalls=[{...call,id:"next",canCancel:false}];
  const rows=[
    [1,"read","done","读取 web-chat.js",1,400],[2,"read","done","读取 web-chat.css",401,270],
    [3,"read","failed","检查旧资源",700,150],[4,"edit","done","修改活动条布局",850,600],
    [5,"note","done","更新进度",1500,0],[6,"context","done","整理上下文",1500,1900],
    [7,"command","done","运行回归测试",3400,5100],[8,"tool","running","检查手机横屏与软键盘布局",8500,null]
  ];
  window.demo={rows,stream:"first",elapsed:42100,reads:[],cancels:[],state:"running",local:true};
  window.refresh=()=>dispatchEvent(new Event("online"));
  window.fetch=async(url,init)=>{
    const packet=init.body&&JSON.parse(init.body);
    const id=init.headers["X-Rewire-Session"];
    if(packet?.op==="web-journal"){
      return {ok:true,json:async()=>({id,ok:true,projection:"activity",more:false,rows:[]})};
    }
    if(packet?.op==="web-activity"){
      demo.reads.push({id,...packet});
      const after=demo.full?0:packet.after;
      const frame={after,elapsed:demo.elapsed,total:demo.rows.at(-1)?.[0]||0,rows:demo.rows.filter(r=>r[0]>after)};
      const data=JSON.parse(JSON.stringify({ok:true,frame,stream:packet.stream}));
      if(demo.hold){demo.hold=false;await new Promise(done=>demo.release=done)}
      return {ok:true,json:async()=>data};
    }
    if(packet?.op==="cancel-call"){
      demo.cancels.push(packet);
      await new Promise(done=>demo.confirm=done);
      demo.state="cancelled";
      control.currentCall=null;
      init={...init,method:"GET",body:undefined};
    }
    const response=await normal(url,init),data=await response.json();
    data.groups[0].local=demo.local;
    if(data.view){
      data.view.activityStream=demo.stream;
      data.view.turns.push({id:call.id,question:"帮我检查手机上的活动条",at:call.at,state:demo.state,answer:""});
    }
    return {...response,json:async()=>data};
  };
}

async function run(browser,engine,width,height,desktop=false){
  const context=await browser.newContext({viewport:{width,height},screen:{width,height},hasTouch:!desktop,
    isMobile:!desktop,userAgent:desktop?undefined:"Mozilla/5.0 (iPhone; CPU iPhone OS 18_1) AppleWebKit/605.1.15 Mobile/15E148",
    serviceWorkers:"block",reducedMotion:width===320?"reduce":"no-preference"});
  try{
    const page=await context.newPage(),errors=[];
    page.setDefaultTimeout(5000);
    page.on("pageerror",e=>errors.push(e.message));
    await page.route("**/*",r=>r.request().isNavigationRequest()?r.fulfill({contentType:"text/html",body:html}):r.abort());
    await page.addInitScript("("+fixture.toString()+")();("+progressFixture.toString()+")()");
    await page.goto("https://rewire.invalid/");
    const $=selector=>page.locator(selector),tap=selector=>desktop?$(selector).click():$(selector).tap();
    const strip="#phone-progress-toggle",cancel="#phone-progress .phone-cancel",steps="#phone-steps";
    const proof=async name=>{
      if(process.env.REWIRE_ACTIVITY_PROOF)await page.screenshot({path:path.join(process.env.REWIRE_ACTIVITY_PROOF,engine+"-"+width+"-"+name+".png")});
    };
    const layout=async()=>{
      const issues=await page.evaluate(()=>{
        const errors=[],box=s=>document.querySelector(s).getBoundingClientRect();
        if(document.documentElement.scrollWidth>innerWidth+1)errors.push("page overflow");
        for(const s of ["#phone-progress","#phone-progress-toggle","#phone-progress .phone-cancel","#phone-elapsed","#phone-latest","#phone-steps",".writebox","#phone-config"]){
          if(!document.querySelector(s)?.getClientRects().length)continue;
          const r=box(s);
          if(r.x<0||r.right>innerWidth+1||r.y<0||r.bottom>innerHeight+1)errors.push([s,r.toJSON()]);
        }
        if(box("#phone-progress").bottom>box(".writebox").top)errors.push("editor covered");
        const list=document.getElementById("phone-steps");
        if(!list.hidden){
          const count=list.clientHeight/list.firstElementChild.offsetHeight;
          if(!Number.isInteger(count)||count<1||count>5)errors.push("partial steps: "+count);
        }
        if(box("#phone-headline").width<32)errors.push("title squeezed out");
        if(box("#phone-elapsed").right>box("#phone-progress .phone-cancel").left)errors.push("clock overlap");
        return errors;
      });
      assert.deepEqual(issues,[]);
    };
    await page.waitForFunction(()=>document.getElementById("phone-elapsed").textContent==="00:42");
    assert.equal(await $("#phone-elapsed").innerText(),"00:42");
    assert.match(await $("#phone-headline").innerText(),/检查手机横屏/);
    if(!desktop)assert.doesNotMatch(await $("#session").innerText(),/本机/);
    assert.equal(await $(cancel).innerText(),"取消本次");
    await page.waitForFunction(()=>demo.reads.some(r=>r.after===7));
    await layout();await proof("strip");
    const editor=await $(".writebox").boundingBox();
    await tap(strip);
    assert.equal(await $("#phone-headline").innerText(),"执行中");
    assert.match(await $(steps+" [data-group]").innerText(),/读取 2 次/);
    assert.match(await $(steps+" .failed").innerText(),/失败 · 检查旧资源/);
    assert.ok(Math.abs(editor.y-(await $(".writebox").boundingBox()).y)<1);
    assert.ok(await $(steps).evaluate(e=>e.scrollHeight-e.clientHeight-e.scrollTop<3));
    await layout();await proof("details");
    await $(steps).evaluate(e=>e.scrollTop=0);
    await $("#phone-latest").waitFor();
    await tap(steps+" [data-group]");
    assert.equal(await $(steps+" .nested").count(),2);
    await page.evaluate(()=>{
      demo.rows[7][2]="done";demo.rows[7][5]=34100;demo.elapsed=3661000;
      demo.rows.push([9,"search","running","搜索 <img> "+("非常长的标题".repeat(12)),42100,null]);
    });
    await page.waitForFunction(()=>document.getElementById("phone-elapsed").textContent==="1:01:01");
    assert.equal(await $(steps+" img").count(),0);
    assert.equal(await $(steps+" .nested").count(),2);
    assert.ok(await $(steps).evaluate(e=>e.scrollTop<3));
    await layout();await tap("#phone-latest");
    assert.ok(await $(steps).evaluate(e=>e.scrollHeight-e.clientHeight-e.scrollTop<3));
    await tap(strip);await layout();
    assert.match(await $("#phone-headline").innerText(),/搜索 <img>/);
    await $("#question").fill("保留草稿\n第二行");
    await tap(strip);
    for(const h of desktop?[400,340]:[300,265]){
      await page.setViewportSize({width,height:h});
      if(desktop)await page.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))));
      else await page.waitForFunction(h=>document.documentElement.style.getPropertyValue("--phone-height")===h+"px",h);
      await layout();await proof("keyboard"+h);
      assert.ok(await $(steps).evaluate(e=>e.scrollHeight-e.clientHeight-e.scrollTop<3));
    }
    await page.setViewportSize({width,height});
    if(!desktop)await page.waitForFunction(h=>document.documentElement.style.getPropertyValue("--phone-height")===h+"px",height);
    await page.keyboard.press("Escape");
    assert.equal(await $(steps).isVisible(),false);
    await page.evaluate(()=>{demo.hold=true});
    await page.waitForFunction(()=>!!demo.release);
    await page.evaluate(()=>{
      demo.local=false;demo.stream="resumed";demo.rows=[[1,"plan","done","新一轮计划",100,820]];
      demo.elapsed=2300;refresh();
    });
    await page.waitForFunction(()=>document.getElementById("phone-headline").innerText.includes("新一轮计划"));
    await page.evaluate(()=>demo.release());
    assert.equal(await $("#phone-elapsed").innerText(),"00:02");
    assert.equal(await page.evaluate(()=>demo.reads.find(r=>r.stream==="resumed").after),0);
    await page.evaluate(()=>{sample.control.paused=true;sample.control.currentCall.state="suspended";refresh()});
    await $("#phone-processing").waitFor({state:"hidden"});
    await tap("#show-calls");
    assert.equal(await $("#call-queue [role=tab]").count(),desktop?3:0);
    if(desktop)await tap("#journal-queue");
    assert.equal(await $("#queue-rows .phone-cancel").count(),1);
    await tap("#hide-calls");
    await page.evaluate(()=>{sample.control.paused=false;sample.control.currentCall.state="running";refresh()});
    await tap(cancel);
    assert.equal(await $(cancel).innerText(),"正在取消…");
    assert.ok(await $(cancel).isDisabled());
    await $(cancel).evaluate(b=>b.click());
    assert.equal(await page.evaluate(()=>demo.cancels.length),1);
    const packet=await page.evaluate(()=>demo.cancels[0]);
    assert.deepEqual(packet,{op:"cancel-call",binding:"node_"+"a".repeat(56),callId:"abc",controlVersion:"c"});
    await page.evaluate(()=>demo.confirm());
    await $(".mine time .cancelled").waitFor();
    assert.equal(await $(".bubble.failed").count(),0);
    assert.equal(await $("#phone-processing").isVisible(),false);
    assert.equal(await $("#question").inputValue(),"保留草稿\n第二行");
    assert.deepEqual(errors,[]);
    console.log("PASS",desktop?"desktop activity":"phone activity",engine,width,height);
  }finally{await context.close()}
}
(async()=>{
  for(const engine of process.argv.length>2?process.argv.slice(2):["chromium","webkit"]){
    const browser=await pw[engine].launch({headless:true});
    try{
      await run(browser,engine,740,535,true);
      for(const [width,height] of [[390,844],[320,568],[844,390]])await run(browser,engine,width,height);
    }finally{await browser.close()}
  }
})().catch(e=>{console.error(e);process.exitCode=1});
