// Called by test-session-groups.py --browser on a fresh loopback image.
const assert=require("node:assert/strict"),pw=require("playwright-core"),path=require("node:path");
const [port,main,sid,other,twin]=process.argv.slice(2);
const origin="http://127.0.0.1:"+port;
const button=id=>'button[data-session="'+id+'"]',actions=id=>'button[data-actions="'+id+'"]';
const folder=name=>'.group-head:has(.pick-name:text-is("'+name+'"))';
const inside=name=>'.session-group:has(> '+folder(name)+') > .group-children';
async function exercise(engine,browser){
  const context=await browser.newContext({viewport:{width:1100,height:710},serviceWorkers:"block"});
  const errors=[];
  context.setDefaultTimeout(5500);
  context.on("page",p=>p.on("pageerror",err=>errors.push(err.message)));
  await context.route("**/*",r=>new URL(r.request().url()).origin===origin?r.continue():r.abort());
  const p=await context.newPage(),q=await context.newPage();
  const loc=s=>p.locator(s),add='[data-owner="'+main+'"]';
  const shot=async name=>{
    if(process.env.REWIRE_GROUP_PROOF)await p.screenshot({path:path.join(process.env.REWIRE_GROUP_PROOF,engine+"-"+name+".png")});
  };
  const refresh=page=>page.evaluate(()=>window.dispatchEvent(new Event("online")));
  const menu=async(name,op,page=p)=>{
    const head=page.locator(folder(name));
    await head.hover();
    await head.locator(".group-more").click();
    await page.locator('[data-command="'+op+'"]').click();
  };
  const confirm=async(page=p)=>{
    await page.locator("#group-save").click();
    await page.locator("#group-dialog").waitFor({state:"hidden"});
  };
  const create=async(name,parent="")=>{
    if(parent)await menu(parent,"create-group");
    else{
      await loc(add).press("ArrowDown");
      await loc('[data-command="create-group"]').click();
    }
    await loc("#group-name").fill(name);await confirm();
    await loc(folder(name)).waitFor();
  };
  const move=async key=>{
    await loc(button(key)).hover();
    await loc(actions(key)).click();
    await loc("#group-session").click();
    await loc("#group-dialog").waitFor();
  };
  const pick=async name=>{
    await loc("#group-destinations label").filter({hasText:name}).click();
    await confirm();
  };
  try{
    for(const page of [p,q]){
      await page.goto(origin+"/");
      await page.locator(button(sid)).click();
      await page.locator("#question:enabled").waitFor();
    }
    await loc("#question").fill("留在原会话的草稿");
    await create("账号系统");
    await create("需求整理","账号系统");
    await create("Bug 修复","账号系统");
    await move(sid);await shot("move");await pick("需求整理");
    await loc(inside("需求整理")+" "+button(sid)).waitFor();
    for(const name of ["账号系统","需求整理","Bug 修复"]){
      const heading=loc(folder(name)+" .group-toggle");
      assert.equal(await heading.textContent(),name);
      assert.equal(await heading.getAttribute("data-tip"),name);
      assert.equal(await heading.getAttribute("aria-label"),name);
    }
    await refresh(q);
    await q.locator(inside("需求整理")+" "+button(sid)).waitFor();
    assert.equal(await loc(button(sid)).count(),1);
    assert.equal(await loc(button(sid)).getAttribute("aria-current"),"true");
    assert.equal(await loc("#question").inputValue(),"留在原会话的草稿");
    await loc(button(other)).dragTo(loc(folder("Bug 修复")+" .group-toggle"));
    await loc(inside("Bug 修复")+" "+button(other)).waitFor();
    await loc(button(twin)).dragTo(loc(folder("Bug 修复")+" .group-toggle"));
    assert.equal(await loc(inside("Bug 修复")+" "+button(twin)).count(),0);
    // Drag a whole branch, then a session into a specific slot in another branch.
    const repairs=loc(folder("Bug 修复")+" .group-toggle");
    const needs=loc(folder("需求整理")+" .group-toggle");
    await repairs.dragTo(needs,{targetPosition:{x:42,y:4}});
    await loc(inside("账号系统")+" > .session-group:first-child > "+folder("Bug 修复")).waitFor();
    await loc(inside("Bug 修复")+" "+button(other)).waitFor();
    const from=await loc(button(other)).boundingBox(),to=await loc(button(sid)).boundingBox();
    await p.mouse.move(from.x+38,from.y+14);
    await p.mouse.down();
    await p.mouse.move(to.x+38,to.y+5,{steps:8});
    await p.mouse.move(to.x+40,to.y+6);
    await loc('[data-drop="before"]').waitFor();
    await shot("insertion");
    await p.mouse.up();
    await loc(inside("需求整理")+" > .session-row:first-child "+button(other)).waitFor();
    await loc(button(other)).dragTo(loc(button(sid)),{targetPosition:{x:42,y:27}});
    await loc(inside("需求整理")+" > .session-row:last-child "+button(other)).waitFor();
    await repairs.click();
    await loc(button(other)).dragTo(repairs);
    await loc(inside("Bug 修复")+" "+button(other)).waitFor();
    await refresh(q);
    await q.locator(inside("账号系统")+" > .session-group:first-child > "+folder("Bug 修复")).waitFor();
    assert.equal(await loc("#question").inputValue(),"留在原会话的草稿");
    console.log("PASS",engine,"subtree reordering, insertion indicator, cross-group placement and collapsed targets");
    await menu("需求整理","session");
    assert.match(await loc("#appearance-agent").textContent(),/账号系统 \/ 需求整理$/);
    await loc("#appearance-name").fill("整理登录流程 "+engine);
    await loc("#appearance-save").click();
    const fresh=loc(inside("需求整理")+' [data-session][aria-current]').filter({hasText:"整理登录流程 "+engine});
    await fresh.waitFor();
    const created=await fresh.getAttribute("data-session");
    assert.notEqual(created,sid);
    await loc(button(sid)).click();
    await loc("#question:enabled").waitFor();
    assert.equal(await loc("#question").inputValue(),"留在原会话的草稿");
    await loc(folder("账号系统")+" .group-toggle").click();
    assert.equal(await loc(folder("账号系统")+" .group-toggle").textContent(),"账号系统");
    assert.equal(await loc(button(sid)).isVisible(),false);
    await p.reload();
    await loc(folder("账号系统")).waitFor();
    assert.equal(await loc(button(sid)).isVisible(),false);
    await loc(folder("账号系统")+" .group-toggle").press("ArrowRight");
    await loc(button(sid)).waitFor();
    await loc("#rail-width").press("Home");
    assert.ok(await loc("#session-list").evaluate(e=>e.scrollWidth<=e.clientWidth));
    await shot("narrow");
    await loc("#rail-width").press("End");
    await shot("tree");
    console.log("PASS",engine,"nested groups, draft retention, two tabs, drag, grouped creation, folding, rail width");
    await refresh(q);
    await q.locator(button(created)).waitFor();
    await menu("需求整理","rename-group",q);
    await q.locator("#group-name").fill("过期的更改");
    await menu("需求整理","rename-group");
    assert.ok(await loc("#group-message").isHidden());
    assert.ok(await loc("#group-save").isDisabled());
    await loc("#group-name").fill("Bug 修复");
    assert.ok(await loc("#group-save").isDisabled());
    await loc("#group-name").fill("产品需求");await confirm();
    await refresh(q);
    await q.locator("#group-message").filter({hasText:"已变化"}).waitFor();
    assert.ok(await q.locator("#group-save").isDisabled());
    await q.keyboard.press("Escape");
    await menu("Bug 修复","move-group");await pick("产品需求");
    await loc(inside("产品需求")+" "+folder("Bug 修复")).waitFor();
    await menu("产品需求","dissolve-group");await confirm();
    await loc(inside("账号系统")+" "+folder("Bug 修复")).waitFor();
    assert.equal(await loc(button(created)).count(),1);
    await loc("#question:enabled").fill("桌面保留的独立草稿");
    const mobile=await browser.newPage({...pw.devices[engine==="webkit"?"iPhone 13":"Pixel 7"],serviceWorkers:"block"});
    mobile.setDefaultTimeout(6500);
    mobile.on("pageerror",err=>errors.push(err.message));
    const m=s=>mobile.locator(s),tap=s=>m(s).tap();
    const manage=async(name,op)=>{
      await tap(name?folder(name)+" .group-more":add);
      await tap('#session-actions [data-command="'+op+'"]');
    };
    const nameGroup=async name=>{await m("#group-name").fill(name);await confirm(mobile)};
    const choose=async name=>{await m("#group-destinations label").filter({hasText:name}).tap();await confirm(mobile)};
    const phoneShot=async name=>{
      if(process.env.REWIRE_GROUP_PROOF)await mobile.screenshot({scale:"css",path:path.join(process.env.REWIRE_GROUP_PROOF,engine+"-phone-"+name+".png")});
    };
    try{
      await mobile.goto(origin+"/");
      await m(inside("账号系统")+" "+button(sid)).waitFor();
      const host='.agent-block[data-machine="'+main+'"] ';
      await tap(host+".host-fold");
      await mobile.reload();
      await m(host+'.host-fold[aria-expanded=false]').waitFor();
      assert.ok(!await m(button(sid)).isVisible());
      assert.ok(await m(host+".host-more").isVisible());
      await tap(host+".host-fold");
      await tap(folder("账号系统")+" .group-toggle");
      await mobile.reload();
      await m(folder("账号系统")+' .group-toggle[aria-expanded=false]').waitFor();
      await tap(folder("账号系统")+" .group-toggle");
      await manage("","create-group");await nameGroup("计划");
      await manage("计划","create-group");await nameGroup("测试");
      await manage("测试","rename-group");await nameGroup("验收");
      await tap(actions(sid));await tap("#group-session");await choose("验收");
      await m(inside("验收")+" "+button(sid)).waitFor();
      assert.equal(await m(folder("验收")+" .group-toggle").textContent(),"验收");
      assert.equal(await m(folder("计划")+" .group-toggle").textContent(),"计划");
      await phoneShot("tree");
      await tap(button(sid));await m("#question:enabled").fill("手机切换前");
      await tap("#phone-session");
      await manage("验收","session");
      await m("#appearance-name").fill("手机会话 "+engine);
      await tap("#appearance-save");
      await m("#phone-name").filter({hasText:"手机会话 "+engine}).waitFor();
      await tap("#phone-session");
      const fresh=m(inside("验收")+" [data-session]").filter({hasText:"手机会话 "+engine});
      const freshId=await fresh.getAttribute("data-session");
      await tap(actions(freshId));await tap("#sort-session");await phoneShot("order");
      if(await m("#group-destinations :checked").inputValue()===""){
        await choose("排在「");
        await m(inside("验收")+" > .session-row:last-child "+button(freshId)).waitFor();
        await tap(actions(freshId));await tap("#sort-session");
      }
      await choose("排在最前");
      await m(inside("验收")+" > .session-row:first-child "+button(freshId)).waitFor();
      await manage("验收","move-group");await choose("账号系统");
      await m(inside("账号系统")+" "+button(freshId)).waitFor();
      await manage("验收","order-row");
      if(await m("#group-destinations :checked").inputValue()===""){
        await choose("排在「Bug 修复」后");
        await manage("验收","order-row");
      }
      await choose("排在最前");
      const leading=inside("账号系统")+" > .session-group:first-child > "+folder("验收");
      await m(leading).waitFor();
      await refresh(p);await loc(leading).waitFor();
      await loc(inside("验收")+" > .session-row:first-child "+button(freshId)).waitFor();
      await manage("验收","dissolve-group");await confirm(mobile);
      await manage("计划","dissolve-group");await confirm(mobile);
      await tap(button(sid));await m("#question:enabled").waitFor();
      assert.equal(await m("#question").inputValue(),"手机切换前");
      await refresh(p);await loc(folder("验收")).waitFor({state:"detached"});
      assert.equal(await loc("#question").inputValue(),"桌面保留的独立草稿");
      console.log("PASS",engine,"phone host/group folds, group editing, moves, nested creation and shared session/subtree order");
    }catch(e){
      await phoneShot("failure");console.error(errors,await m("#group-message").textContent());throw e;
    }finally{await mobile.close()}
    await move(sid);await pick("主机下");
    await loc(".agent-block > .session-row "+button(sid)).waitFor();
    await menu("Bug 修复","dissolve-group");await confirm();
    await menu("账号系统","dissolve-group");await confirm();
    await loc(".session-group").waitFor({state:"detached"});
    assert.ok(await loc(button(other)).isVisible());
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,"stale dialog, rename, subtree move, safe dissolution and move to root");
  }catch(err){
    await shot("failure");
    console.error(engine,errors,await loc("#group-message").textContent(),await loc("#room-warning").textContent());
    throw err;
  }finally{await context.close()}
}
(async()=>{
  for(const engine of ["chromium","webkit"]){
    const browser=await pw[engine].launch();
    try{await exercise(engine,browser)}finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack);process.exitCode=1});
