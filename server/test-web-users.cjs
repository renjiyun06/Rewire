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
    await page.locator("#web-empty").waitFor();
    assert.equal(await page.locator("#web-identity").textContent(),"viewer");
    assert.equal(await page.locator("#session-list").count(),0);
    await shot("empty");
    await page.locator("#web-empty [data-web-logout]").click();
    await page.locator("#web-login").waitFor();
    await login("demo","demo-pass");
    await page.locator("#session-list [data-session]").first().waitFor();
    await context.clearCookies();
    await page.evaluate(()=>window.dispatchEvent(new Event("online")));
    await page.locator("#web-login").waitFor();
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,view,"login, refresh, role, multi-tab logout, expiry");
  }finally{await browser.close()}
}
(async()=>{for(const engine of ["chromium","webkit"])for(const phone of [false,true])await run(engine,phone)})()
  .catch(err=>{console.error(err);process.exitCode=1});
