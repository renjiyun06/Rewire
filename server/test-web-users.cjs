// Invoked by test-web-users.py with a disposable, loopback-only account directory.
const assert=require("node:assert/strict");
const path=require("node:path"),pw=require("playwright-core");
const url="https://127.0.0.1:"+Number(process.argv[2])+"/";

async function checkLoginView(page,phone){
  const original=page.viewportSize();
  const state=()=>page.locator(".signal").first().evaluate(el=>{
    const style=getComputedStyle(el);
    return [style.animationName,style.animationPlayState];
  });
  assert.deepEqual(await state(),["flow","running"]);
  await page.locator("#web-username").focus();
  assert.deepEqual(await state(),["flow","paused"]);
  await page.emulateMedia({reducedMotion:"reduce"});
  await page.waitForFunction(()=>matchMedia("(prefers-reduced-motion: reduce)").matches &&
    document.getAnimations().length===0);
  assert.ok(await page.evaluate(()=>getComputedStyle(document.body).getPropertyValue("--rw-color-action").trim()));
  for(const viewport of [original,...(phone?[{width:320,height:480},{width:568,height:320}]:[])]){
    await page.setViewportSize(viewport);
    assert.ok(await page.evaluate(()=>{
      const submit=document.querySelector("#web-login .primary").getBoundingClientRect();
      return document.documentElement.scrollWidth<=innerWidth && submit.bottom<=innerHeight &&
        submit.height>=44 && document.querySelector("#web-eye").getBoundingClientRect().width>=44;
    }),"Login must fit "+JSON.stringify(viewport));
  }
  await page.setViewportSize(original);
  await page.locator("#web-username").blur();
  await page.emulateMedia({reducedMotion:"no-preference"});
}

async function run(engine,phone){
  const browser=await pw[engine].launch();
  try{
    const context=await browser.newContext({ignoreHTTPSErrors:true,reducedMotion:"no-preference",
      viewport:phone?{width:360,height:740}:{width:1100,height:700},
      ...(phone?{isMobile:true,hasTouch:true,userAgent:"Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Mobile/15E148 Safari/604.1"}:{})});
    context.setDefaultTimeout(6000);
    const page=await context.newPage(),errors=[];
    const view=phone?"phone":"desktop";
    const shot=async name=>{
      if(process.env.REWIRE_LOGIN_PROOF)
        await page.screenshot({path:path.join(process.env.REWIRE_LOGIN_PROOF,engine+"-"+view+"-"+name+".png")});
    };
    const login=async(name,password)=>{
      await page.locator("#web-username").fill(name);
      await page.locator("#web-password").fill(password);
      await page.locator("#web-password").press("Enter");
    };
    page.on("pageerror",err=>errors.push(err.message));
    await page.goto(url);
    await page.locator("#web-login").waitFor();
    assert.equal(await page.locator("#session-list").count(),0);
    await checkLoginView(page,phone);
    await shot("login");
    await page.locator("#web-eye").click();
    assert.equal(await page.locator("#web-password").getAttribute("type"),"text");
    await page.locator("#web-eye").click();
    await login("demo","wrong");
    await page.getByText("用户名或密码不正确，请重试。").waitFor();
    await login("demo","demo-pass");
    await page.locator("#session-list [data-session]").first().waitFor();
    assert.ok((await page.locator("#session-list").innerText()).includes("PrivateRoom"));
    assert.ok(!(await page.evaluate(()=>document.cookie)).includes("Rewire"));
    await page.reload();
    await page.locator("#session-list [data-session]").first().waitFor();
    const second=await context.newPage();
    await second.goto(url);
    await second.locator("#session-list [data-session]").first().waitFor();
    if(phone){
      await page.locator("#home-intro [data-web-logout]").waitFor();
      await shot("home");
      await page.locator("#session-list [data-session]").first().click();
      await page.locator("#phone-more").click();
    }else await page.locator("#app-more").click();
    const signOut=page.locator((phone?"#phone-actions":"#app-menu")+" [data-web-logout]");
    await signOut.waitFor();
    assert.ok((await signOut.innerText()).includes("demo"));
    await shot("menu");
    await signOut.click();
    await page.locator("#web-login").waitFor();
    await second.locator("#web-login").waitFor();
    await second.close();
    await login("viewer","访客登录");
    const member=".dm-member";
    await page.locator(member).waitFor();
    assert.equal(await page.locator("#web-identity").textContent(),"viewer");
    assert.equal(await page.locator("#session-list").count(),0);
    if(phone){
      await page.locator("#dm-new:enabled").waitFor();
      assert.ok(!await page.locator("#dm-pane").isVisible());
    }
    if(!phone){
      await page.locator(".dm-item").first().waitFor();
      assert.ok(await page.evaluate(()=>getComputedStyle(document.querySelector(".dm-member")).display==="grid"&&
        document.querySelector("#dm-pane").getBoundingClientRect().left>=168));
    }
    await shot("member");
    await page.locator(member+" [data-web-logout]").click();
    await page.locator("#web-login").waitFor();
    await login("demo","demo-pass");
    await page.locator("#session-list [data-session]").first().waitFor();
    await context.clearCookies();
    await page.evaluate(()=>window.dispatchEvent(new Event("online")));
    await page.locator("#web-login").waitFor();
    if(phone)await phoneChats(browser,page,login,errors,shot);
    else await directChats(browser,page,login,errors,shot);
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,view,"login, refresh, role, multi-tab logout, expiry");
  }finally{await browser.close()}
}
async function phoneChats(browser,page,login,errors,shot){
  const viewer=await browser.newPage({...pw.devices["Pixel 7"],ignoreHTTPSErrors:true,serviceWorkers:"block"});
  viewer.setDefaultTimeout(7000);
  viewer.on("pageerror",e=>errors.push(e.message));
  const row=p=>p.locator(".dm-item").filter({hasText:subject});
  const subject="手机讨论 "+Date.now().toString().slice(-6);
  const tap=s=>page.locator(s).tap();
  try{
    await login("demo","demo-pass");
    await viewer.goto(url);
    await viewer.locator("#web-username").fill("viewer");
    await viewer.locator("#web-password").fill("访客登录");
    await viewer.locator("#web-password").press("Enter");
    await viewer.locator(".dm-member #dm-new:enabled").waitFor();
    assert.equal(await viewer.locator("#session").count(),0);
    await tap("#home-directory #chats-tab");
    await tap("#dm-new:enabled");
    await tap("#dm-peer");
    await page.getByRole("option",{name:"viewer",exact:true}).tap();
    await page.locator("#dm-subject").fill(subject);
    await shot("new-chat");
    await tap("#dm-create");
    await page.locator("#dm-text:visible").waitFor();
    assert.ok(!await page.locator("#phone-home").isVisible());
    assert.ok(!await page.locator("#phone-caption h1").isVisible());
    await page.locator("#dm-text").fill("你好");
    await page.locator("#dm-text").press("Enter");
    await page.locator("#dm-text").pressSequentially("hello");
    assert.equal(await page.locator("#dm-text").inputValue(),"你好\nhello");
    await tap("#dm-send");
    await row(viewer).locator(".dm-count").waitFor();
    await row(viewer).tap();
    await viewer.locator(".dm-theirs").waitFor();
    assert.equal(await viewer.locator(".dm-theirs p").textContent(),"你好\nhello");
    await tap("#dm-back");
    await page.locator("#home-directory .dm-item").first().waitFor();
    await tap("#sessions-tab");
    await page.locator(".session-item").first().tap();
    await page.locator("#question:enabled").fill("会话草稿");
    await viewer.locator("#dm-text").fill("已收到");
    await viewer.locator("#dm-send").tap();
    await page.locator("#phone-session.dm-unread").waitFor();
    await tap("#phone-session");
    await page.locator("#phone-picker #chats-unread").waitFor();
    await tap("#chats-tab");
    await row(page).locator(".dm-count").waitFor();
    await shot("unread");
    await row(page).tap();
    await page.locator(".dm-theirs").waitFor();
    await page.locator("#dm-text").fill("聊天草稿");
    await shot("conversation");
    for(const viewport of [{width:320,height:540},{width:740,height:330},{width:360,height:740}]){
      await page.setViewportSize(viewport);
      await page.waitForFunction(()=>{
        const rect=id=>document.getElementById(id).getBoundingClientRect();
        return rect("dm-send").bottom<=innerHeight&&rect("dm-back").height>=44&&
          rect("dm-feed").height>60&&document.documentElement.scrollWidth<=innerWidth;
      });
    }
    await tap("#dm-back");
    await page.locator("#phone-picker .dm-draft").waitFor();
    await tap("#sessions-tab");
    await page.locator(".session-item[aria-current]").tap();
    assert.equal(await page.locator("#question").inputValue(),"会话草稿");
    await tap("#phone-session");await tap("#chats-tab");
    await row(page).tap();
    assert.equal(await page.locator("#dm-text").inputValue(),"聊天草稿");
    await page.reload();
    await page.locator(".dm-theirs").waitFor();
    assert.equal(await page.locator("#dm-title").textContent(),subject);
    await tap("#dm-back");await tap("#picker-close");
    await page.locator("#question:enabled").waitFor();
    await viewer.reload();
    await viewer.locator(".dm-mine").waitFor();
    await viewer.locator("#dm-back").tap();
    await viewer.locator("#dm-new").tap();
    await viewer.locator("#dm-peer").tap();
    await viewer.getByRole("option",{name:"demo",exact:true}).tap();
    await viewer.locator("#dm-create").tap();
    await viewer.locator("#dm-title:text-is('demo')").waitFor();
    assert.equal(await viewer.locator("#session-list").count(),0);
    console.log("PASS phone owner and member chats, home, switcher, unread, drafts, multiline, rotation, reload");
  }catch(e){await shot("chat-failure");console.error(errors);throw e}
  finally{await viewer.close()}
}
async function directChats(browser,page,login,errors,shot){
  const ctx=await browser.newContext({ignoreHTTPSErrors:true,viewport:{width:940,height:680}});
  ctx.setDefaultTimeout(8000);
  const member=await ctx.newPage();
  member.on("pageerror",e=>errors.push(e.message));
  page.on("pageerror",e=>console.log("ERROR",e.message));
  await login("demo","demo-pass");
  await member.goto(url);
  await member.locator("#web-username").fill("viewer");
  await member.locator("#web-password").fill("访客登录");
  await member.locator("#web-password").press("Enter");
  const entry=page.locator(".agent-block").filter({hasText:"PrivateRoom"});
  const fold=entry.locator(".host-fold");
  await fold.waitFor();
  // Compare the *rendered* glyph boxes, independent of the buttons' hit areas.
  const icons=await page.evaluate(()=>{
    const icon=selector=>{
      const svg=document.querySelector(selector+" svg");
      const symbol=document.querySelector(svg.querySelector("use").getAttribute("href"));
      const path=symbol.querySelector("path"),rect=svg.getBoundingClientRect();
      return {left:rect.left,shape:path.getAttribute("d"),style:[rect.width,rect.height,
        symbol.getAttribute("viewBox"),path.getAttribute("stroke-width"),path.getAttribute("stroke-linecap"),
        path.getAttribute("stroke-linejoin")]};
    };
    return ["#archive-open",".host-fold","#dm-fold","#dm-new"].map(icon);
  });
  assert.deepEqual(icons[3].style,icons[0].style);
  assert.deepEqual(icons[1].style,[14,14,...icons[0].style.slice(2)]);
  assert.deepEqual(icons[1],icons[2]);
  const center=button=>button.evaluate(b=>{const r=b.getBoundingClientRect();return r.x+r.width/2});
  assert.equal(await center(entry.locator(".host-more")),await center(page.locator("#dm-new")));
  assert.equal(icons[1].shape,await page.locator("#rw-chevron-down path").getAttribute("d"));
  const arrow=button=>button.locator("svg").first().evaluate(svg=>{
    const r=svg.getBoundingClientRect(),b=svg.parentElement.getBoundingClientRect();
    return [r.width,r.height,r.x-b.x,r.y-b.y,svg.querySelector("use").getAttribute("href")];
  });
  const chatFold=page.locator("#dm-fold"),chatArrow=await arrow(chatFold),hostArrow=await arrow(fold);
  assert.deepEqual(chatArrow.slice(0,4),hostArrow.slice(0,4));
  await shot("expanded");
  await fold.click();
  await chatFold.click();
  assert.deepEqual(await arrow(fold),hostArrow);
  assert.deepEqual(await arrow(chatFold),chatArrow);
  await shot("collapsed");
  await chatFold.click();
  assert.ok(!await entry.locator(".session-item").first().isVisible());
  await page.reload();
  await entry.waitFor();
  assert.equal(await fold.getAttribute("aria-expanded"),"false");
  await fold.click();
  await fold.hover();await entry.locator(".host-more").click();
  await page.locator('#group-menu [data-command="host-status"]').click();
  await page.locator("#host-dialog").waitFor();
  await entry.locator(".session-item").first().click();
  await page.locator("#host-dialog").waitFor({state:"hidden"});
  await page.locator("#question").fill("原会话的草稿");
  await page.locator("#dm-new").click();
  const peer=page.getByRole("combobox",{name:"和谁聊"}),choices=page.getByRole("listbox",{name:"和谁聊"});
  assert.ok(await page.locator("#dm-create").isDisabled());
  const peerArrow=await arrow(peer);
  assert.deepEqual(peerArrow.slice(0,2),[14,14]);
  await peer.click();
  assert.deepEqual(await arrow(peer),peerArrow);
  assert.deepEqual(await choices.getByRole("option").allTextContents(),["peer","viewer"]);
  await shot("user-picker");
  await choices.getByRole("option",{name:"viewer",exact:true}).click();
  assert.equal((await peer.innerText()).trim(),"viewer");
  assert.ok(!await choices.isVisible());
  const name="需求讨论 "+Date.now().toString().slice(-4);
  const row=p=>p.locator(".dm-item").filter({hasText:name});
  await page.locator("#dm-subject").fill(name);
  await peer.click();
  await shot("user-selected");
  assert.equal(await choices.locator("[aria-selected=true]").textContent(),"viewer");
  await peer.press("Home");
  assert.equal(await choices.locator("[data-active]").textContent(),"peer");
  await peer.press("Escape");
  assert.ok(!await choices.isVisible()&&await page.locator("#dm-dialog").isVisible());
  assert.equal((await peer.innerText()).trim(),"viewer");
  assert.equal(await page.locator("#dm-subject").inputValue(),name);
  await peer.click();
  await page.locator("#dm-new-title").click();
  assert.equal(await peer.getAttribute("aria-expanded"),"false");
  await page.locator("#dm-subject").focus();
  await shot("new-chat");
  await page.locator("#dm-create").click();
  await page.locator("#dm-text").fill("今天有空看一下报价吗？");
  await page.locator("#dm-text").press("Enter");
  await page.locator("#dm-messages .dm-mine").waitFor();
  await row(member).locator(".dm-count").waitFor();
  await row(member).click();
  await member.locator("#dm-messages .dm-theirs").waitFor();
  await member.locator("#dm-text").fill("可以，我下午两点有空。");
  await member.locator("#dm-send").click();
  await page.locator("#dm-messages .dm-theirs").waitFor();
  await page.locator("#dm-text").fill("那我们两点见。");
  await fold.locator(".node-name").click();
  assert.ok(await page.locator("#dm-text").isVisible());
  assert.equal(await page.locator("#dm-text").inputValue(),"那我们两点见。");
  assert.ok(!await page.locator("#host-dialog").isVisible());
  await shot("owner-chat");
  await page.locator("#dm-fold").click();
  assert.ok(!await row(page).isVisible());
  await fold.click();
  await entry.locator(".session-item").first().click();
  assert.equal(await page.locator("#question").inputValue(),"原会话的草稿");
  await page.locator("#dm-fold").click();
  await row(page).click();
  assert.equal(await page.locator("#dm-text").inputValue(),"那我们两点见。");
  await member.reload();
  await member.locator("#dm-messages .dm-mine").waitFor();
  if(process.env.REWIRE_LOGIN_PROOF)
    await member.screenshot({path:path.join(process.env.REWIRE_LOGIN_PROOF,browser.browserType().name()+"-member-chat.png")});
  await member.setViewportSize({width:580,height:560});
  await member.locator("#dm-back").click();
  await member.locator("#dm-new").click();
  const memberPeer=member.locator("#dm-peer");
  await memberPeer.press("ArrowDown");
  await memberPeer.press("End");
  await memberPeer.press("Enter");
  assert.equal((await memberPeer.innerText()).trim(),"peer");
  await memberPeer.click();
  const bounds=await member.locator("#dm-contacts").boundingBox();
  assert.ok(bounds.y>=0&&bounds.y+bounds.height<=560);
  await memberPeer.press("Escape");
  await memberPeer.press("Escape");
  await member.locator("#dm-dialog").waitFor({state:"hidden"});
  await row(member).click();
  await member.locator("#dm-text").fill("<strong>纯文本</strong>");
  await member.locator("#dm-text").press("Enter");
  await page.getByText("<strong>纯文本</strong>",{exact:true}).waitFor();
  assert.equal(await page.locator("#dm-messages strong").count(),0);
  // A second conversation can omit its topic. Each side sees the other person's name.
  await page.locator("#dm-new").click();
  await peer.press("v");
  await peer.press("Enter");
  assert.equal((await peer.innerText()).trim(),"viewer");
  await page.locator("#dm-create").click();
  await page.locator("#dm-title:text-is('viewer')").waitFor();
  assert.equal(await page.locator("#dm-text").inputValue(),"");
  await page.locator("#dm-text").fill("第一行");
  await page.locator("#dm-text").press("Shift+Enter");
  await page.locator("#dm-text").pressSequentially("abc");
  await page.locator("#dm-text").press("Enter");
  await page.locator("#dm-messages .dm-mine").waitFor();
  assert.equal(await page.locator("#dm-messages p").textContent(),"第一行\nabc");
  await member.locator("#dm-back").click();
  const chatId=await page.locator(".dm-item[aria-current=true]").getAttribute("data-chat");
  const untitled=member.locator('.dm-item[data-chat="'+chatId+'"]');
  await untitled.locator(".dm-count").waitFor();
  await untitled.click();
  await member.locator("#dm-messages .dm-theirs").waitFor();
  assert.equal(await member.locator("#dm-title").textContent(),"demo");
  await row(page).click();
  assert.equal(await page.locator("#dm-text").inputValue(),"那我们两点见。");
  await ctx.close();
  console.log("PASS desktop chats, bidirectional delivery, host folds, drafts, narrow and refresh");
}
(async()=>{for(const engine of ["chromium","webkit"])for(const phone of [false,true])await run(engine,phone)})()
  .catch(err=>{console.error(err);process.exitCode=1});
