// Called by test-session-archive.py --browser with a disposable loopback relay.
const assert=require("node:assert/strict"),pw=require("playwright-core"),path=require("node:path");
const [port,sid,other,twin,last]=process.argv.slice(2);
assert.ok(/^\d+$/.test(port)&&[sid,other,twin,last].every(id=>/^node_[a-f0-9]{56}$/.test(id)));
const origin="http://127.0.0.1:"+port;
async function exercise(engine,browser){
  const context=await browser.newContext({viewport:{width:1120,height:730},serviceWorkers:"block"});
  const errors=[],actions=[],pins=[];
  const button=id=>'button[data-session="'+id+'"]',more=id=>'button[data-actions="'+id+'"]';
  context.setDefaultTimeout(6000);
  context.on("page",p=>p.on("pageerror",err=>errors.push(err.message)));
  await context.route("**/*",r=>{
    const req=r.request();
    if(new URL(req.url()).origin!==origin)return r.abort();
    if(new URL(req.url()).pathname.startsWith("/downloads/"))
      return r.fulfill({contentType:"application/octet-stream",body:"test download"});
    if(req.method()==="POST"&&req.url().endsWith("/node/sessions")){
      const packet=req.postDataJSON();
      if(["archive","unarchive"].includes(packet.op))actions.push([packet.op,req.headers()["x-rewire-session"]]);
      if(["pin","unpin"].includes(packet.op))pins.push([packet.op,req.headers()["x-rewire-session"]]);
    }
    return r.continue();
  });
  const p=await context.newPage(),q=await context.newPage(),loc=s=>p.locator(s);
  const shot=async name=>{
    if(process.env.REWIRE_ARCHIVE_PROOF)await p.screenshot({path:path.join(process.env.REWIRE_ARCHIVE_PROOF,engine+"-"+name+".png")});
  };
  const refresh=page=>page.evaluate(()=>window.dispatchEvent(new Event("online")));
  const menu=async key=>{
    await loc(button(key)).hover();
    await loc(more(key)).click();
    await loc("#archive-action").waitFor();
  };
  try{
    for(const page of [p,q]){
      await page.goto(origin+"/");
      await page.locator(button(sid)).click();
      await page.locator("#question:enabled").waitFor();
      await page.locator("#history .reply-md").first().waitFor();
    }
    assert.equal(await loc(".agent-block").first().locator(".session-more").count(),2);
    // The archive and app menu share one row, even at the minimum rail width.
    await loc("#rail-width").press("Home");
    assert.equal(await loc("#rail-width").getAttribute("aria-valuenow"),"168");
    const archive=loc("#archive-open"),moreApps=loc("#app-more"),appMenu=loc("#app-menu");
    const download=appMenu.locator("a[download]");
    assert.equal(await archive.locator("span").textContent(),"");
    assert.equal((await archive.boundingBox()).y,(await moreApps.boundingBox()).y);
    assert.ok(!await appMenu.isVisible());
    await moreApps.press("ArrowDown");
    await appMenu.waitFor();
    assert.equal(await appMenu.locator('[role="menuitem"]:visible').count(),1);
    assert.ok(await download.evaluate(a=>a===document.activeElement));
    const rect=await appMenu.boundingBox();
    assert.ok(rect.x>=0&&rect.y>=0&&rect.y+rect.height<=(await moreApps.boundingBox()).y);
    const file=await download.getAttribute("download");
    assert.match(file,/^Rewire-Agent-v[0-9.]+-Windows-x64\.exe$/);
    assert.equal(await download.getAttribute("href"),"/downloads/"+file);
    await p.keyboard.press("Escape");
    assert.ok(!await appMenu.isVisible()&&await moreApps.evaluate(b=>b===document.activeElement));
    await moreApps.click();
    await loc("#question").click();
    assert.ok(!await appMenu.isVisible());
    await moreApps.click();
    const saved=p.waitForEvent("download");
    await download.click();
    assert.equal((await saved).suggestedFilename(),file);
    assert.ok(!await appMenu.isVisible());
    await p.evaluate(()=>{
      const e=new Event("beforeinstallprompt",{cancelable:true});
      e.prompt=async()=>{window.installCalls=(window.installCalls||0)+1};
      window.dispatchEvent(e);
    });
    await moreApps.click();
    await loc("#install").waitFor();
    await shot("apps");
    await p.keyboard.press("ArrowDown");
    assert.equal(await p.evaluate(()=>document.activeElement.id),"install");
    await p.keyboard.press("Enter");
    assert.equal(await p.evaluate(()=>window.installCalls),1);
    assert.ok(!await appMenu.isVisible());
    await moreApps.click();
    assert.ok(!await loc("#install").isVisible());
    await moreApps.click();
    assert.ok(!await appMenu.isVisible());
    await loc("#rail-width").press("Enter");
    console.log("PASS",engine,"compact footer, keyboard, download link and optional installation");
    await loc("#question").fill("请保留这份草稿");
    await q.locator("#question").fill("另一页的草稿");
    const rows=page=>page.locator(".agent-block").first().locator("[data-session]").evaluateAll(
      items=>items.map(b=>b.dataset.session));
    const marker=key=>button(key)+" .pin-mark";
    const original=await rows(p);
    const togglePin=async(key,wasPinned)=>{
      await menu(key);
      assert.equal(await loc("#pin-action").textContent(),wasPinned?"取消置顶":"置顶会话");
      await loc("#pin-action").click();
      await loc(marker(key)).waitFor({state:wasPinned?"detached":"visible"});
    };
    assert.equal(await loc(".agent-block").nth(1).locator("[data-session]").first().getAttribute("data-session"),twin);
    await loc(more(other)).press("ArrowDown");
    assert.ok(await loc("#pin-action").evaluate(b=>b===document.activeElement));
    await p.keyboard.press("ArrowDown");
    assert.ok(await loc("#archive-action").evaluate(b=>b===document.activeElement));
    await p.keyboard.press("Home");
    await p.keyboard.press("Enter");
    await loc(marker(other)).waitFor();
    assert.equal((await rows(p))[0],other);
    assert.equal(await loc(button(sid)).getAttribute("aria-current"),"true");
    assert.equal(await loc("#question").inputValue(),"请保留这份草稿");
    await refresh(q);
    await q.locator(marker(other)).waitFor();
    assert.equal((await rows(q))[0],other);
    assert.equal(await q.locator("#question").inputValue(),"另一页的草稿");
    await togglePin(sid,false);
    assert.deepEqual((await rows(p)).slice(0,2),[sid,other]);
    await menu(sid);
    await shot("pinned");
    await p.keyboard.press("Escape");
    await togglePin(other,true);
    await togglePin(sid,true);
    assert.deepEqual(await rows(p),original);
    assert.ok(await loc(marker(twin)).isVisible());
    assert.equal(await loc("#question").inputValue(),"请保留这份草稿");
    assert.deepEqual(pins,[["pin",other],["pin",sid],["unpin",other],["unpin",sid]]);
    await loc("#rail-width").press("Home");
    await togglePin(last,false);
    const second=loc(".agent-block").nth(1);
    assert.equal(await second.locator("[data-session]").first().getAttribute("data-session"),last);
    assert.ok(await loc(button(last)).evaluate(row=>{
      const rail=document.querySelector("#session-list").getBoundingClientRect(),r=row.getBoundingClientRect();
      return r.top>=rail.top&&r.bottom<=rail.bottom&&row.scrollWidth<=row.clientWidth;
    }));
    await shot("long-list");
    await togglePin(last,true);
    assert.deepEqual(await rows(p),original);
    await loc("#rail-width").press("Enter");
    console.log("PASS",engine,"per-host pins, keyboard, independent drafts, narrow rail and long list");
    await menu(sid);
    await shot("menu");
    await p.keyboard.press("Escape");
    assert.equal(await loc("#archive-menu").isVisible(),false);
    await menu(sid);
    await loc("#archive-action").click();
    await loc("#archive-restore").waitFor();
    await loc(button(sid)).waitFor({state:"detached"});
    await loc("#archive-undo").waitFor();
    assert.equal(await loc("#archive-open span").textContent(),"1");
    const number=await loc("#archive-open span").boundingBox();
    assert.ok(number.x+number.width<(await moreApps.boundingBox()).x);
    assert.equal(await loc("#question").isVisible(),false);
    assert.ok(await loc("#send").isDisabled());
    assert.ok((await loc("#history").textContent()).includes("测试完成"));
    await refresh(q);
    await q.locator("#archive-bar").waitFor();
    assert.ok(await q.locator("#question").isDisabled());
    await shot("archived");
    await loc("#archive-undo").click();
    await loc("#question:enabled").waitFor();
    assert.equal(await loc("#question").inputValue(),"请保留这份草稿");
    await refresh(q);
    await q.locator("#question:enabled").waitFor();
    assert.equal(await q.locator("#question").inputValue(),"另一页的草稿");
    await menu(other);
    await loc("#archive-action").click();
    await loc(button(other)).waitFor({state:"detached"});
    assert.equal(await loc("#question").inputValue(),"请保留这份草稿");
    await loc("#archive-open").click();
    assert.equal(await loc(".session-item").count(),1);
    await loc(button(other)).click();
    await loc("#archive-restore").waitFor();
    await shot("list");
    await loc("#archive-restore").click();
    await loc(button(sid)).waitFor();
    await loc(button(sid)).click();
    await loc("#question:enabled").waitFor();
    assert.equal(await loc("#question").inputValue(),"请保留这份草稿");
    await loc("#archive-open").click();
    assert.equal(await loc(".directory-note").textContent(),"暂无已归档的会话");
    await loc("#archive-back").click();
    assert.deepEqual(await rows(p),original);
    await p.setViewportSize({width:390,height:680});
    await loc("#picker-open").click();
    await togglePin(other,false);
    await q.reload();
    await q.locator(marker(other)).waitFor();
    assert.equal((await rows(q))[0],other);
    await togglePin(other,true);
    await moreApps.click();
    await appMenu.waitFor();
    await p.keyboard.press("Escape");
    assert.ok(!await appMenu.isVisible()&&await moreApps.isVisible());
    await menu(other);
    await p.keyboard.press("Escape");
    await loc("#archive-open").click();
    assert.equal(await loc("#archive-back").isVisible(),true);
    await loc("#archive-back").click();
    await loc("#picker-close").click();
    assert.equal(await loc("#question").inputValue(),"请保留这份草稿");
    assert.deepEqual(actions,[["archive",sid],["unarchive",sid],["archive",other],["unarchive",other]]);
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,"desktop archive, two tabs, drafts, undo, background row, restore and empty list");
  }catch(e){
    await shot("failed");
    console.error(engine,errors,(await loc("body").innerText()).slice(0,350));
    throw e;
  }finally{await context.close()}
}
async function touch(engine,browser){
  const ctx=await browser.newContext({viewport:{width:390,height:760},isMobile:true,hasTouch:true,
    userAgent:"Mozilla/5.0 (iPhone) AppleWebKit/605.1.15 Mobile/15E148",serviceWorkers:"block"});
  const p=await ctx.newPage();
  p.setDefaultTimeout(6000);
  try{
    await p.goto(origin+"/");
    const more=p.locator('[data-actions="'+other+'"]'),pin=p.locator("#pin-action");
    if(!await p.locator("#session-list").isVisible())await p.locator("#picker-open").tap();
    await more.tap();
    assert.ok(!await p.locator("#archive-action").isVisible());
    assert.equal(await pin.textContent(),"置顶会话");
    await pin.tap();
    const mark=p.locator('[data-session="'+other+'"] .pin-mark');
    await mark.waitFor();
    await more.tap();
    assert.equal(await pin.textContent(),"取消置顶");
    if(process.env.REWIRE_ARCHIVE_PROOF)await p.screenshot({path:path.join(process.env.REWIRE_ARCHIVE_PROOF,engine+"-phone.png")});
    await pin.tap();
    await mark.waitFor({state:"detached"});
    console.log("PASS",engine,"mobile web pin and unpin, no archive command");
  }finally{await ctx.close()}
}
(async()=>{
  for(const engine of ["chromium","webkit"]){
    const browser=await pw[engine].launch();
    try{await exercise(engine,browser);await touch(engine,browser)}finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack);process.exitCode=1});
