// Called by test-session-archive.py --browser with a disposable loopback relay.
const assert=require("node:assert/strict"),pw=require("playwright-core"),path=require("node:path");
const [port,sid,other,twin,last,main]=process.argv.slice(2);
assert.ok(/^\d+$/.test(port)&&[sid,other,twin,last,main].every(id=>/^node_[a-f0-9]{56}$/.test(id)));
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
    assert.ok(!await loc("#pin-action").isVisible());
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
    const original=await rows(p);
    assert.deepEqual(original,[main,other,sid]);
    assert.equal(await loc(".pin-mark").count(),0);
    assert.equal(await loc(more(main)).count(),0);
    assert.ok(await loc(button(twin)).evaluate(b=>b.draggable));
    assert.notEqual(await loc(".agent-block").nth(1).locator("[data-session]").first().getAttribute("data-session"),twin);
    await loc(more(other)).press("ArrowDown");
    assert.ok(await loc("#archive-action").evaluate(b=>b===document.activeElement));
    await p.keyboard.press("Escape");
    const expectRows=async(page,ids)=>{
      await page.waitForFunction(expected=>[...document.querySelectorAll(".agent-block:first-child [data-session]")]
        .map(b=>b.dataset.session).join()===expected.join(),ids);
    };
    const drag=async(source,target,after=false)=>{
      await loc(button(source)).dragTo(loc(button(target)),{targetPosition:{x:38,y:after?27:4}});
    };
    await drag(sid,main);
    await expectRows(p,[sid,main,other]);
    assert.equal(await loc(button(sid)).getAttribute("aria-current"),"true");
    assert.equal(await loc("#question").inputValue(),"请保留这份草稿");
    await refresh(q);
    await expectRows(q,[sid,main,other]);
    assert.equal(await q.locator("#question").inputValue(),"另一页的草稿");
    await drag(sid,other,true);
    await expectRows(p,original);
    await loc(button(main)).press("Alt+ArrowDown");
    await expectRows(p,[other,main,sid]);
    await loc(button(main)).press("Alt+ArrowUp");
    await expectRows(p,original);
    await loc("#rail-width").press("Home");
    const second=loc(".agent-block").nth(1);
    await loc(button(last)).scrollIntoViewIfNeeded();
    assert.ok(await loc(button(last)).evaluate(row=>{
      const rail=document.querySelector("#session-list").getBoundingClientRect(),r=row.getBoundingClientRect();
      return r.top>=rail.top&&r.bottom<=rail.bottom&&row.scrollWidth<=row.clientWidth;
    }));
    await shot("long-list");
    const previous=await second.locator("[data-session]").nth(-2).getAttribute("data-session");
    await drag(last,previous);
    await second.locator(".session-row:nth-last-child(2) "+button(last)).waitFor();
    await drag(last,previous,true);
    await second.locator(".session-row:last-child "+button(last)).waitFor();
    const list=loc("#session-list"),railBox=await list.boundingBox(),start=await loc(button(last)).boundingBox();
    const scroll=await list.evaluate(el=>el.scrollTop);
    assert.ok(scroll>40);
    await p.mouse.move(start.x+44,start.y+12);
    await p.mouse.down();
    await p.mouse.move(start.x+44,railBox.y+15,{steps:8});
    await p.mouse.move(start.x+43,railBox.y+12);
    await p.waitForFunction(before=>document.getElementById("session-list").scrollTop<before-30,scroll);
    await p.mouse.move(railBox.x+railBox.width+120,railBox.y+100);
    await p.mouse.up();
    await loc("#session-list.sorting").waitFor({state:"detached"});
    assert.equal(await second.locator("[data-session]").last().getAttribute("data-session"),last);
    assert.deepEqual(await rows(p),original);
    assert.deepEqual(pins,[]);
    await loc("#rail-width").press("Enter");
    console.log("PASS",engine,"desktop drag order, independent drafts, no pin actions, narrow rail and long list");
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
    await drag(other,main);
    await expectRows(p,[other,main,sid]);
    await q.reload();
    await expectRows(q,[other,main,sid]);
    await drag(other,main,true);
    await expectRows(p,original);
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
  const errors=[],loc=s=>p.locator(s),tap=s=>loc(s).tap();
  p.on("pageerror",e=>errors.push(e.message));
  const session=key=>loc('[data-session="'+key+'"]');
  const actions=async key=>{
    const button=loc('[data-actions="'+key+'"]');
    const box=await button.boundingBox();
    assert.ok(box.width>=44&&box.height>=44);
    await button.tap();
    await loc("#session-actions[open]").waitFor();
    assert.equal(await loc("#session-actions-title").innerText(),await session(key).locator(".pick-name").innerText());
  };
  const pin=async(key,on)=>{
    await actions(key);
    assert.equal(await loc("#pin-action").textContent(),on?"置顶会话":"取消置顶");
    if(key===main){
      assert.ok(!await loc("#archive-action").isVisible()&&!await loc("#archive-hint").isVisible());
      if(process.env.REWIRE_ARCHIVE_PROOF)await p.screenshot({path:path.join(process.env.REWIRE_ARCHIVE_PROOF,engine+(on?"-main-home.png":"-main-switcher.png"))});
    }
    await tap("#pin-action");
    await session(key).locator(".pin-mark").waitFor({state:on?"visible":"detached"});
  };
  const archive=async key=>{
    await actions(key);
    await tap("#archive-action");
    await session(key).waitFor({state:"detached"});
    await loc("#archive-undo").waitFor();
  };
  try{
    await p.goto(origin+"/");
    const home=p.locator("#phone-home"),pinned=home.locator('[data-session="'+twin+'"]');
    await pinned.locator(".pin-mark").waitFor();
    const firstPin=block=>block.locator("[data-shortcut]").first().getAttribute("data-shortcut");
    assert.equal(await firstPin(home.locator(".agent-block").nth(1)),twin);
    const order=()=>home.locator("[data-session]").evaluateAll(rows=>rows.map(b=>b.dataset.session));
    const initial=await order();
    await pin(other,true);
    assert.equal(await firstPin(home),other);
    await pin(main,true);
    assert.equal(await firstPin(home),main);
    assert.deepEqual(await order(),initial);
    await pin(other,false);
    await archive(other);
    await tap("#archive-undo");
    await session(other).waitFor();
    assert.ok(await home.isVisible());
    await archive(other);
    await tap("#archive-open");
    await actions(other);
    assert.ok(!await loc("#pin-action").isVisible());
    assert.equal(await loc("#archive-action").textContent(),"移回列表");
    await tap("#archive-action");
    await home.locator("#archive-open").waitFor();
    await session(other).waitFor();
    assert.ok(await home.isVisible());
    await home.locator('[data-shortcut="'+twin+'"]').tap();
    await home.waitFor({state:"hidden"});
    await loc("#question").fill("手机草稿");
    const list=p.locator("#phone-picker #session-list"),row=id=>list.locator('[data-session="'+id+'"]');
    await p.locator("#phone-session").tap();
    const checkSelection=async id=>{
      const selected=list.locator('.session-row.selected [aria-current="true"]');
      await selected.waitFor();
      assert.equal(await selected.getAttribute("data-session"),id);
      assert.equal(await selected.locator('use[href="#rw-check"]').count(),0);
    };
    await checkSelection(twin);
    await row(twin).locator(".pin-mark").waitFor();
    await row(main).locator(".pin-mark").waitFor();
    await pin(main,false);
    assert.equal(await row(twin).getAttribute("aria-current"),"true");
    assert.equal(await loc("#question").inputValue(),"手机草稿");
    assert.equal(await firstPin(list.locator(".agent-block").nth(1)),twin);
    await actions(twin);
    await p.keyboard.press("Escape");
    assert.ok(!await loc("#session-actions").isVisible()&&await list.isVisible());
    await pin(last,true);
    assert.equal(await firstPin(list.locator(".agent-block").nth(1)),last);
    await pin(last,false);
    await archive(other);
    assert.equal(await row(twin).getAttribute("aria-current"),"true");
    await tap("#archive-open");
    await row(other).waitFor();
    await tap("#archive-back");
    await row(twin).waitFor();
    await tap("#archive-undo");
    await row(other).waitFor();
    assert.equal(await loc("#question").inputValue(),"手机草稿");
    assert.ok(await list.evaluate(el=>{
      const style=getComputedStyle(el);
      if(el.scrollHeight<=el.clientHeight||style.overflowY!=="auto"||style.scrollbarWidth!=="none")return false;
      el.scrollTop=el.scrollHeight;
      return el.scrollTop>0&&el.offsetWidth===el.clientWidth;
    }),"long phone menu scrolls without a scrollbar");
    if(process.env.REWIRE_ARCHIVE_PROOF)await p.screenshot({path:path.join(process.env.REWIRE_ARCHIVE_PROOF,engine+"-phone.png")});
    const rect=await row(last).boundingBox();
    await row(last).tap({position:{x:rect.width-12,y:rect.height/2}});
    await list.waitFor({state:"hidden"});
    assert.equal(await row(last).getAttribute("aria-current"),"true");
    await p.locator("#phone-session").tap();
    await checkSelection(last);
    await archive(last);
    await tap("#picker-close");
    await loc("#archive-restore").waitFor();
    assert.ok(!await loc("#question").isVisible());
    await tap("#archive-restore");
    await loc("#question:enabled").waitFor();
    await tap("#phone-session");
    await row(twin).tap();
    assert.equal(await loc("#question").inputValue(),"手机草稿");
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,"mobile home and switcher, pin, archive, undo, restore, long list, drafts");
  }finally{await ctx.close()}
}
(async()=>{
  for(const engine of ["chromium","webkit"]){
    const browser=await pw[engine].launch();
    try{await exercise(engine,browser);await touch(engine,browser)}finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack);process.exitCode=1});
