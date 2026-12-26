// Local fixture. No connections to the relay, no writes to a real conversation.
const assert=require("node:assert/strict"),pw=require("playwright-core");
const {html,fixture}=require("./test-web-phone.cjs");
const strip=require("node:path").join(__dirname,"../design/generated/42c-flow.png");
async function check(browser,engine,mode){
  const page=await browser.newPage({viewport:{width:1140,height:780},serviceWorkers:"block",
    reducedMotion:mode==="reduced"?"reduce":"no-preference"});
  let loads=0;
  const errors=[];
  page.setDefaultTimeout(7500);
  page.on("pageerror",e=>errors.push(e.message));
  await page.addInitScript(fixture);
  await page.addInitScript(()=>{
    const original=window.fetch;
    window.fetch=(...args)=>window.disconnected?Promise.reject(new Error("Offline")):original(...args);
    window.cycles=0;
    const observer=new MutationObserver(records=>{
      if(records.some(r=>[...r.addedNodes].some(n=>n.matches?.("canvas.brand-icon"))))cycles++;
    });
    observer.observe(document,{childList:true,subtree:true});
  });
  await page.route("**/*",r=>{
    if(r.request().isNavigationRequest())return r.fulfill({contentType:"text/html",body:html});
    if(new URL(r.request().url()).pathname==="/42c-flow.png"){
      loads++;
      return mode==="missing"?r.abort():r.fulfill({path:strip,contentType:"image/png"});
    }
    return r.abort();
  });
  try{
    await page.goto("https://rewire.invalid/");
    await page.locator(".bubble").first().waitFor();
    const staticIcon=page.locator("h2 svg.brand-icon");
    if(mode==="normal")await page.waitForFunction(()=>cycles===1);
    await staticIcon.waitFor();
    // Count colored pixels from the isolated icon, including in WebKit's <use> shadow tree.
    const png=await staticIcon.screenshot();
    const colored=await page.evaluate(async b64=>{
      const img=new Image();img.src="data:image/png;base64,"+b64;await img.decode();
      const c=document.createElement("canvas"),ctx=c.getContext("2d");ctx.drawImage(img,0,0);
      const rgba=ctx.getImageData(0,0,img.width,img.height).data;
      let n=0;for(let i=0;i<rgba.length;i+=4)if(rgba[i+2]-rgba[i]>22)n++;
      return n;
    },png.toString("base64"));
    assert.ok(colored>25,engine+" static mark missing: "+colored);
    const field=page.locator("#question");
    await field.fill("local");
    await page.locator("#send").click();
    await page.waitForFunction(()=>requests.length===1);
    await page.locator(".session-item").nth(1).click();
    await page.waitForFunction(()=>document.querySelector(".session-item:nth-of-type(2)[aria-current=true]")||document.querySelectorAll(".session-item")[1]?.getAttribute("aria-current")==="true");
    for(let k=0;k<3;k++)await page.evaluate(()=>window.dispatchEvent(new Event("online")));
    await page.waitForTimeout(230);
    assert.equal(await page.evaluate(()=>cycles),mode==="normal"?1:0);
    assert.equal(loads,mode==="reduced"?0:1);
    if(mode==="normal"){
      await page.evaluate(()=>{window.disconnected=true;window.dispatchEvent(new Event("online"))});
      await page.waitForFunction(()=>document.querySelector("#room-sub").textContent.includes("重试"));
      await page.evaluate(()=>{window.disconnected=false;window.dispatchEvent(new Event("online"))});
      await page.waitForFunction(()=>cycles===2);
      await staticIcon.waitFor();
      assert.equal(await page.evaluate(()=>cycles),2);
    }
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,mode,"tinted pixels:",colored);
  }finally{await page.close()}
}
(async()=>{
  for(const engine of ["chromium","webkit"]){
    const browser=await pw[engine].launch({headless:true});
    try{for(const mode of ["normal","reduced","missing"])await check(browser,engine,mode)}
    finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack.slice(0,490));process.exitCode=1});
