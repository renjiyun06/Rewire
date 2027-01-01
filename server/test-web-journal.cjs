// Reuse the actual compiled assets. No outside network or live chat.
const assert=require("node:assert/strict");
const {html,fixture}=require("./test-web-phone.cjs");
const pw=require("playwright-core");
function mockJournal(){
  const normal=window.fetch;
  window.events=Array.from({length:150},(_,i)=>({
    seq:i+1,at:Date.now(),call:"ff3db410-9528-44c9-b583-039137987605",kind:i%2?"tool":"command",run:"first",
    status:"done",text:"工具完成 "+i+" <img src=none onerror=alert(1)>"
  }));
  window.reads=0;
  window.fetch=async(url,init)=>{
    const p=init.body&&JSON.parse(init.body);
    if(p?.op!=="web-journal")return normal(url,init);
    reads++;
    const active=p.projection==="activity";
    const source=active?events.filter(r=>r.seq%2===0).map(r=>({...r,kind:r.seq===2?"request":"note",text:"说明 "+r.seq+" <img src=none>"})):events;
    const matching=source.filter(r=>r.seq>p.after&&(!p.before||r.seq<p.before));
    const rows=p.after||p.follow?matching.slice(0,60):matching.slice(-60);
    if(p.before&&window.slowOlder)await new Promise(resolve=>{window.allowOlder=resolve});
    if(active&&window.hold)await new Promise(resolve=>{window.release=resolve});
    return {ok:true,json:async()=>({ok:true,id:init.headers["X-Rewire-Session"],rows,
      ...(active?{projection:"activity",more:matching.length>60}:{})})};
  };
}
async function openFixture(browser,phone){
  const viewport=phone?{width:360,height:690}:{width:1080,height:820};
  const page=await browser.newPage({viewport,screen:viewport,isMobile:phone,hasTouch:phone,
    userAgent:phone?"Mozilla/5.0 (iPhone; CPU iPhone OS 18_1) AppleWebKit/605.1.15 Mobile/15E148":undefined});
  const errors=[];
  page.on("pageerror",e=>{errors.push(e.message);console.error(e.message)});
  page.setDefaultTimeout(4800);
  await page.route("**/*",r=>r.request().isNavigationRequest()?r.fulfill({contentType:"text/html",body:html}):r.abort());
  await page.addInitScript("("+fixture.toString()+")();("+mockJournal.toString()+")()");
  await page.goto("https://rewire.invalid/");
  return {page,errors};
}
async function test(browser,phone){
  const {page,errors}=await openFixture(browser,phone);
  const click=id=>phone?page.tap("#"+id):page.click("#"+id);
  const visible=id=>page.locator("#"+id).isVisible();
  const selected=async id=>assert.equal(await page.locator("#"+id).getAttribute("aria-selected"),"true");
  if(phone)await click("phone-more");
  else{
    await page.locator("#question").fill("保留的草稿");
    const editor=await page.locator(".writebox").boundingBox();
    await page.locator("#show-calls").press("Enter");
    await page.waitForSelector('#call-queue [data-seq="150"]');
    assert.equal(await page.evaluate(()=>document.activeElement.id),"journal-activity");
    const tabs=page.locator("#call-queue [role=tab]");
    assert.deepEqual(await tabs.evaluateAll(items=>items.map(b=>b.firstChild.textContent)),["活动","时间线","调用队列"]);
    await selected("journal-activity");
    assert.equal(await visible("queue-rows"),false);
    assert.equal(await page.locator("#journal-queue #call-count").innerText(),"1");
    await page.keyboard.press("ArrowRight");
    await selected("journal-all");
    await page.keyboard.press("End");
    await selected("journal-queue");
    assert.ok(await visible("queue-rows")&&!await visible("journal-pane"));
    assert.match(await page.locator("#queue-rows").innerText(),/检查日志/);
    assert.deepEqual(await page.locator(".writebox").boundingBox(),editor);
    const count=await page.evaluate(()=>reads);
    await page.waitForTimeout(850);
    assert.equal(await page.evaluate(()=>reads),count);
    await page.keyboard.press("Escape");
    assert.ok(!await visible("call-queue"));
    assert.equal(await page.locator("#question").inputValue(),"保留的草稿");
  }
  await click(phone?"phone-journal":"show-journal");
  const wait=seq=>page.waitForSelector('#journal-rows [data-seq="'+seq+'"]');
  await wait(150);
  await selected("journal-all");
  assert.equal(await visible("journal-dialog"),phone);
  assert.equal(await visible("call-queue"),!phone);
  assert.equal(await page.locator("#call-queue [role=tab]").count(),phone?0:3);
  assert.equal(await page.locator("#journal-earlier,#journal-later,#journal-pane footer").count(),0);
  assert.equal(await page.locator("#journal-rows img").count(),0);
  const list=page.locator("#journal-rows");
  const scroll=top=>list.evaluate((node,y)=>node.scrollTop=y==null?node.scrollHeight:y,top);
  const pinned=()=>page.waitForFunction(()=>{
    const node=document.getElementById("journal-rows");
    return node.scrollHeight-node.clientHeight-node.scrollTop<3;
  });
  const offset=seq=>list.evaluate((node,n)=>node.querySelector('[data-seq="'+n+'"]').getBoundingClientRect().top-node.getBoundingClientRect().top,seq);
  const checkTop=async(first,earlier)=>{
    await page.evaluate(()=>{window.slowOlder=true;window.allowOlder=null});
    await scroll(0);
    await page.waitForFunction(()=>!!window.allowOlder);
    const y=await offset(first);
    await page.evaluate(()=>{window.slowOlder=false;window.allowOlder()});
    await wait(earlier);
    assert.ok(Math.abs(await offset(first)-y)<2,"prepending changed the visible row");
  };
  await pinned();
  assert.equal(await visible("journal-latest"),false);
  assert.equal(await list.locator("[data-seq]").count(),60);
  assert.ok(await page.evaluate(()=>{const d=document.getElementById("journal-pane").parentElement;return d.scrollWidth<=d.clientWidth+1&&d.getBoundingClientRect().right<=innerWidth+1}));
  // Slow pages arrive while reading. Keep the current row under the pointer.
  await checkTop(91,31);
  await checkTop(31,1);
  assert.ok(await visible("journal-latest"));
  const top=await list.evaluate(e=>e.scrollTop);
  await page.evaluate(()=>events.push({...events.at(-1),seq:151,kind:"end",text:"执行器结束"}));
  await page.waitForTimeout(850);
  assert.equal(await list.evaluate(e=>e.scrollTop),top);
  assert.equal(await list.locator('[data-seq="151"]').count(),0);
  await scroll(null);
  await wait(151);
  await pinned();
  assert.equal(await visible("journal-latest"),false);
  await scroll(0);
  const section=list.locator(".trace-call").first();
  await section.locator(":scope > summary").click();
  assert.equal(await section.getAttribute("open"),null);
  await section.locator(":scope > summary").click();
  await click("journal-activity");
  await wait(32);
  assert.equal(await list.locator(".journal-message").count(),60);
  assert.equal(await list.locator("img,details").count(),0);
  assert.ok(!(await list.innerText()).includes("工具完成"));
  await checkTop(32,2);
  assert.match(await list.locator('[data-seq="2"] span').innerText(),/^收到请求 ff3db410/);
  await click("journal-latest");
  await pinned();
  await page.evaluate(()=>events.push({...events.at(-1),seq:152}));
  await wait(152);
  await pinned();
  assert.ok(await list.evaluate(d=>d.scrollWidth<=d.clientWidth+1));
  // An in-flight follow response must never pull a reader back down.
  await page.evaluate(()=>{window.hold=true;window.release=null});
  await page.waitForFunction(()=>!!window.release);
  await scroll(0);
  await page.waitForSelector("#journal-latest");
  await page.evaluate(()=>{window.hold=false;window.release()});
  await page.waitForTimeout(120);
  assert.equal(await list.evaluate(e=>e.scrollTop),0);
  await scroll(null);
  await pinned();
  await page.evaluate(()=>{window.hold=true;window.release=null});
  await page.waitForFunction(()=>!!window.release);
  await click("journal-all");
  await wait(151);
  await page.evaluate(()=>window.release());
  await page.waitForTimeout(100);
  assert.equal(await list.locator(".journal-message").count(),0);
  assert.equal(await list.locator(".trace-call").count(),1);
  await click(phone?"journal-close":"hide-calls");
  const count=await page.evaluate(()=>reads);
  await page.waitForTimeout(950);
  assert.equal(await page.evaluate(()=>reads),count);
  assert.equal(await page.locator("#journal-rows details").count(),0);
  if(!phone){
    // A slow response cannot reappear after a session or permission change.
    await click("show-calls");
    await page.evaluate(()=>{window.release=null;window.hold=true});
    await click("journal-activity");
    await page.waitForFunction(()=>!!window.release);
    await page.locator("#session-list .session-item").nth(1).click();
    await page.waitForFunction(()=>document.getElementById("room-title").textContent==="会话 02");
    await page.evaluate(()=>{window.hold=false;window.release()});
    assert.ok(!await visible("call-queue"));
    assert.equal(await page.locator("#journal-rows [data-seq]").count(),0);
    await click("show-calls");
    await selected("journal-activity");
    await wait(152);
    await page.evaluate(()=>{sample.access="read";dispatchEvent(new Event("online"))});
    await page.waitForSelector("#show-journal",{state:"hidden"});
    assert.ok(await visible("queue-rows"));
    assert.equal(await page.locator("#call-queue [role=tab]").count(),0);
    assert.equal(await page.locator("#journal-rows [data-seq]").count(),0);
    await page.evaluate(()=>{sample.access="write";dispatchEvent(new Event("online"))});
    await wait(152);
    await selected("journal-activity");
    await click("hide-calls");
  }
  assert.deepEqual(errors,[]);
  console.log("PASS "+(phone?"mobile":"desktop")+" journal history, activity, paging, stale responses, live update, safe text and close");
  await page.close();
}
async function testSteps(browser){
  const {page,errors}=await openFixture(browser,false);
  const list=page.locator("#journal-rows");
  await page.evaluate(()=>{
    const source=events[0];
    window.events=[];
    window.eventRow=(kind,status,step,name,durationMs=null,run="one",call=source.call)=>{
      const seq=events.length+1;
      const suffix={running:"开始",done:"完成",failed:"失败"}[status];
      events.push({seq,at:source.at+1000*seq,call,run,kind,status,details:{step,durationMs},
        text:name+(step?" · "+suffix:"")+(durationMs==null?"":" · "+durationMs+" ms")});
    };
    eventRow("request","done",0,"进入队列",null,"");
    eventRow("lease","done",0,"领取调用");
    eventRow("command","running",17,"核对记录");
    eventRow("command","done",17,"核对记录",110);
    // Parallel steps can finish in the opposite order.
    eventRow("tool","running",18,"检索说明");
    eventRow("tool","running",19,"检查链接");
    eventRow("tool","done",19,"检查链接",35);
    eventRow("tool","done",18,"检索说明",15);
    eventRow("tool","failed",20,"查找 <img src=none>",55);
    eventRow("tool","done",21,"核对记录",51);
    eventRow("tool","done",21,"核对记录",32,"two");
    eventRow("tool","done",22,"延迟补传 · 更新",20,"two");
    eventRow("tool","done",23,"更新",20,"two");
    eventRow("tool","done",24,"更新",21,"two","other");
    for(let i=15;i<63;i++)eventRow(i%2?"read":"search","done",i,"文档 "+i,22,"two","other");
    eventRow("tool","running",63,"确认显示",null,"two","other");
    window.slowOlder=true;
  });
  await page.click("#show-journal");
  await page.waitForSelector('#journal-rows [data-seq="63"][data-state="running"] .spinner');
  assert.equal(await list.locator(".trace-batch").count(),1);
  const batch=list.locator(".trace-batch > summary");
  assert.equal(await batch.locator(".trace-total").innerText(),"2 次");
  assert.equal(await batch.locator(".trace-name").innerText(),"调用工具");
  assert.equal(await batch.locator(".trace-duration").innerText(),"50 ms");
  assert.equal(await batch.locator(".trace-icon use").getAttribute("href"),"#rw-tool");
  assert.equal(await list.locator('[data-seq="9"] .trace-state').innerText(),"失败");
  assert.equal(await list.locator("img").count(),0);
  // The first visible step is originally missing its start event on the previous page.
  await list.evaluate(n=>{n.querySelector('[data-seq="4"]').parentElement.open=true;n.scrollTop=0});
  await page.waitForFunction(()=>!!window.allowOlder);
  const offset=seq=>list.evaluate((n,key)=>n.querySelector('[data-seq="'+key+'"]').getBoundingClientRect().top-n.getBoundingClientRect().top,seq);
  const before=await offset(4);
  await page.evaluate(()=>{window.slowOlder=false;window.allowOlder()});
  const detail=list.locator('[data-key="step3"][open]');
  await detail.waitFor();
  assert.ok(Math.abs(await offset(3)-before)<2);
  assert.deepEqual(await detail.locator(".trace-index").allTextContents(),["#3","#4"]);
  assert.equal(await list.locator('[data-seq="4"]').count(),0);
  await batch.click();
  assert.deepEqual(await list.locator(".trace-children .trace-name").allTextContents(),["检索说明","检查链接"]);
  await list.locator('[data-seq="5"]').click();
  assert.deepEqual(await list.locator('[data-key="step5"] .trace-index').allTextContents(),["#5","#8"]);
  await page.evaluate(()=>eventRow("tool","done",63,"确认显示",1300,"two","other"));
  await list.evaluate(n=>n.scrollTop=n.scrollHeight);
  await page.waitForSelector('#journal-rows [data-seq="63"][data-state="done"]');
  assert.equal(await list.locator('[data-seq="63"] .trace-duration').innerText(),"1.3 秒");
  assert.equal(await list.locator('.trace-batch[open] [data-key="step5"][open]').count(),1);
  assert.deepEqual(errors,[]);
  await page.close();
  console.log("PASS paired steps spanning pages, parallel tool groups, icons, failures, boundaries and live completion");
}
async function testWindow(browser){
  const {page,errors}=await openFixture(browser,false);
  const list=page.locator("#journal-rows");
  const wait=n=>page.waitForSelector('#journal-rows [data-seq="'+n+'"]');
  const bottom=()=>list.evaluate(n=>n.scrollTop=n.scrollHeight);
  await page.evaluate(()=>{
    const record=events[0];
    window.events=[];
    window.append=count=>{
      while(count--){
        const seq=events.length+1;
        events.push({...record,seq,kind:seq%2?"read":"tool",text:"记录 "+seq});
      }
    };
  });
  await page.click("#show-journal");
  await page.getByText("暂无记录",{exact:true}).waitFor();
  await page.evaluate(()=>append(661));
  await wait(661);
  const earliest=async()=>{
    for(const n of [122,62,2,1]){
      await list.evaluate(el=>el.scrollTop=0);
      await wait(n);
    }
    assert.equal(await list.locator("[data-seq]").count(),480);
    assert.equal(await list.locator('[data-seq="661"]').count(),0);
  };
  await earliest();
  await page.evaluate(()=>append(75));
  await bottom();
  await wait(736);
  assert.equal(await list.locator("[data-seq]").count(),480);
  assert.ok(await list.evaluate(n=>n.scrollHeight-n.clientHeight-n.scrollTop<3));
  await list.evaluate(el=>el.scrollTop=0);
  await wait(197);
  await page.click("#journal-latest");
  await wait(736);
  assert.equal(await list.locator("[data-seq]").count(),60);
  assert.ok(await page.locator("#journal-latest").isHidden());
  assert.deepEqual(errors,[]);
  await page.close();
  console.log("PASS empty journal, multiple pages of new records, bounded history, scroll to bottom and jump to latest");
}
async function testWheel(browser){
  const {page,errors}=await openFixture(browser,false);
  const list=page.locator("#journal-rows");
  await page.evaluate(()=>{
    const item=events[0];
    window.events=Array.from({length:600},(_,i)=>({...item,seq:i+1,kind:"tool",
      text:"调用工具 · 完成 · 20 ms",details:{step:i+1,durationMs:20}}));
  });
  await page.click("#show-journal");
  await list.getByText("480 次",{exact:true}).waitFor();
  // Eight pages can collapse into a single group, with no native scroll range.
  assert.ok(await list.evaluate(el=>el.scrollHeight===el.clientHeight));
  await list.hover();
  await page.mouse.wheel(0,-140);
  await page.waitForSelector("#journal-latest");
  assert.equal(await list.locator('[data-seq="600"]').count(),0);
  await page.mouse.wheel(0,140);
  await list.locator('[data-seq="600"]').waitFor({state:"attached"});
  await page.evaluate(()=>events.push({...events.at(-1),kind:"command",seq:601,text:"检查调用"}));
  await page.waitForSelector('#journal-rows [data-seq="601"]');
  assert.ok(await page.locator("#journal-latest").isHidden());
  await list.locator(".trace-batch > summary").click();
  await list.locator('.trace-batch[open] [data-seq="122"]').waitFor();
  await list.evaluate(el=>el.scrollTop=0);
  await list.locator('.trace-batch[open] [data-seq="62"]').waitFor();
  assert.deepEqual(errors,[]);
  await page.close();
  console.log("PASS wheel navigation on compacted history and preservation of expanded groups");
}
async function testStatusColumn(browser){
  const page=await browser.newPage({viewport:{width:1080,height:820},reducedMotion:"reduce"});
  const errors=[];
  page.on("pageerror",e=>errors.push(e.message));
  page.setDefaultTimeout(3800);
  await page.route("**/*",r=>r.request().isNavigationRequest()?r.fulfill({
    contentType:"text/html",body:html.replace("<body",'<body data-web-user="fixture"')
  }):r.abort());
  await page.addInitScript("("+fixture.toString()+")();("+function sidebar(){
    const group=sample.group;
    group.agent="工作电脑";
    group.sessions[0].name="默认会话";
    for(const [i,item] of group.sessions.entries()){
      item.busy=true;if(i)item.archiveBinding="move-"+i;
    }
    group.sessions[1].name="较长的会话名称".repeat(12);
    group.sessions.push({...group.sessions[1],id:"node_"+"c".repeat(56),name:"没有菜单",archiveBinding:""});
    const original=window.fetch;
    window.fetch=async(url,init={})=>{
      if(url==="/node/sessions"&&(!init.body||JSON.parse(init.body).op!=="overview"))return original(url,init);
      return {ok:false,status:503,headers:{get:()=>null},json:async()=>({ok:false})};
    };
  }.toString()+")();");
  await page.goto("https://rewire.invalid/");
  const rail=page.locator("#session-list"),items=rail.locator(".session-item");
  await items.first().locator(".spinner").waitFor();
  const x=async icon=>{const box=await icon.boundingBox();return box.x+box.width/2};
  const check=async expected=>{
    for(const item of await items.all()){
      const pos=await x(item.locator(".spinner"));
      assert.ok(Math.abs(pos-expected)<1,"session spinner shifted: "+pos+" vs "+expected);
    }
  };
  const host=rail.locator(".host-fold").first();
  for(const width of [200,315]){
    await page.evaluate(v=>document.querySelector(".room").style.setProperty("--rail-width",v+"px"),width);
    await page.mouse.move(0,0);
    const expected=await x(items.first().locator(".spinner"));
    assert.ok(Math.abs((await rail.boundingBox()).width-width)<2);
    await check(expected);
    await items.nth(1).hover();
    await check(expected);
    const more=rail.locator(".session-more").last();
    await more.hover();
    assert.ok((await more.boundingBox()).x>expected+7);
    await check(expected);
    await host.click();
    const spinning=host.locator(".spinner");
    assert.ok(Math.abs(await x(spinning)-expected)<1,"host and session status columns differ");
    await page.mouse.move(0,0);
    assert.ok(Math.abs(await x(spinning)-expected)<1);
    await host.click();
  }
  assert.deepEqual(errors,[]);
  await page.close();
  console.log("PASS desktop host and session status column, idle, selected, hovered and menu-free rows");
}
(async()=>{
  const browser=await pw.chromium.launch({executablePath:process.env.CHROME_BIN});
  try{
    await testStatusColumn(browser);
    await testWheel(browser);
    await testSteps(browser);
    await testWindow(browser);
    for(const phone of [false,true])await test(browser,phone);
  }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
