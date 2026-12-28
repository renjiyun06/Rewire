// Run via test-reply-files.py --browser with Playwright and a disposable image.
const assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),pw=require("playwright-core");
const [port,sid]=process.argv.slice(2);
assert.ok(/^\d+$/.test(port)&&/^node_[a-f0-9]{56}$/.test(sid));
const origin="http://127.0.0.1:"+port;
async function exercise(browser,mobile){
  const ctx=await browser.newContext({viewport:mobile?{width:390,height:760}:{width:1120,height:730},
    isMobile:mobile,hasTouch:mobile,serviceWorkers:"block",acceptDownloads:true,
    ...(mobile?{userAgent:"Mozilla/5.0 (iPhone) AppleWebKit/605.1.15 Mobile/15E148"}:{})});
  const p=await ctx.newPage(),errors=[];
  p.on("pageerror",e=>errors.push(e.message));
  p.setDefaultTimeout(7500);
  await p.route("**/*",r=>{
    if(new URL(r.request().url()).origin===origin)return r.continue();
    errors.push("external request");return r.abort();
  });
  const press=loc=>mobile?loc.tap():loc.click();
  const download=async(loc,name,bytes)=>{
    const [item]=await Promise.all([p.waitForEvent("download"),press(loc)]);
    assert.equal(item.suggestedFilename(),name);
    assert.deepEqual(fs.readFileSync(await item.path()),bytes);
  };
  try{
    await p.goto(origin+"/");
    if(mobile)await press(p.locator("#phone-session"));
    await press(p.locator('[data-session="'+sid+'"]:visible').first());
    const thumb=p.locator(".reply-picture img");
    await thumb.waitFor();
    assert.equal(await p.locator(".reply-md img").count(),1);
    assert.equal(await thumb.evaluate(img=>img.naturalWidth),32);
    await press(thumb);
    const panel=p.locator(".picture-viewer[open]");
    const action=name=>panel.getByRole("button",{name,exact:true});
    const checkFrame=async()=>{
      await panel.locator(".picture-zoom:enabled").waitFor();
      const image=panel.locator("img");
      assert.equal(await image.evaluate(el=>el.naturalWidth),32);
      assert.match(await panel.locator(".picture-details").textContent(),/32 × 32/);
      const {width,height}=p.viewportSize(),box=await panel.boundingBox();
      assert.ok(box.width<=Math.min(840,width-24)&&box.height<=height*.81);
      assert.ok(Math.abs(2*box.x+box.width-width)<=2&&Math.abs(2*box.y+box.height-height)<=2);
      assert.ok(await panel.locator("header").evaluate(el=>el.scrollWidth<=el.clientWidth));
      return box;
    };
    const frame=await checkFrame();
    await press(action("原始大小"));
    await panel.locator(".actual img").waitFor();
    assert.deepEqual(await panel.boundingBox(),frame);
    await press(action("适应窗口"));
    assert.equal(await panel.locator(".actual").count(),0);
    await download(action("保存原图"),"首页.png",fs.readFileSync(path.join(__dirname,"../client/assets/tray-dark-32.png")));
    await press(action("关闭"));
    await panel.waitFor({state:"detached"});
    if(mobile)await p.setViewportSize({width:320,height:568});
    await press(thumb);
    await checkFrame();
    if(mobile)await p.touchscreen.tap(5,5);else await p.keyboard.press("Escape");
    await panel.waitFor({state:"detached"});
    assert.equal(await p.locator(".reply-download use").getAttribute("href"),"#file-icon-hex");
    await download(p.locator(".reply-download"),"示例.bin",Buffer.from(Uint8Array.from({length:256*1900},(_,i)=>i)));
    assert.deepEqual(errors,[]);
    console.log("PASS",browser.browserType().name(),mobile?"mobile":"desktop","inline preview, full image, original and file downloads, no external loads");
  }finally{await ctx.close()}
}
(async()=>{
  for(const engine of process.env.CHROME?["chromium"]:["chromium","webkit"]){
    const browser=await pw[engine].launch(process.env.CHROME?{executablePath:process.env.CHROME}:{});
    try{await exercise(browser,false);await exercise(browser,true)}finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack);process.exitCode=1});
