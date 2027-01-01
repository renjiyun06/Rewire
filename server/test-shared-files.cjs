// Real HTTPS owner workspace on a disposable VM. No live accounts or downloads.
const assert=require("node:assert/strict"),fs=require("node:fs/promises"),path=require("node:path");
const {chromium}=require("playwright-core");
const url="https://127.0.0.1:"+Number(process.argv[2])+"/";
const proof=process.env.REWIRE_SHARED_PROOF;
async function check(browser,device){
  const phone=device!=="desktop";
  const context=await browser.newContext({ignoreHTTPSErrors:true,acceptDownloads:true,
    viewport:phone?{width:390,height:844}:{width:1180,height:765},
    ...(phone?{isMobile:true,hasTouch:true,userAgent:device==="android"?"Mozilla/5.0 (Linux; Android 15) Mobile":"Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) Mobile"}:{})});
  const page=await context.newPage(),errors=[];
  const shot=async label=>{if(proof)await page.screenshot({path:path.join(proof,label+".png")})};
  page.on("pageerror",err=>errors.push(err.message));
  page.setDefaultTimeout(12000);
  try{
    await page.goto(url);
    await page.locator("#web-username").fill("demo");
    await page.locator("#web-password").fill("demo-pass");
    await page.locator("#web-password").press("Enter");
    await page.locator("#session-list [data-session]").first().waitFor({state:"attached"});
    if(phone){
      assert.equal(await page.locator("#shared-open, #shared-files").count(),0);
      await page.setViewportSize({width:960,height:500});
      assert.equal(await page.locator("#shared-open, #shared-files").count(),0);
      return;
    }
    await context.grantPermissions(["clipboard-read","clipboard-write"]);
    await page.locator("#shared-open").click();
    await page.locator(".shared-empty").waitFor();
    assert.match(await page.locator(".shared-guide").innerText(), /列出和取用.*取回全部/);
    await shot("empty");
    const name="开发资料 01.zip",buffer=Buffer.alloc(9*1024*1024+17,0xa3);
    await page.locator("#shared-pick").setInputFiles([
      {name,mimeType:"application/zip",buffer},
      {name:"年度汇总.xlsx",mimeType:"application/octet-stream",buffer:Buffer.from("test")},
      {name:"项目说明.md",mimeType:"text/markdown",buffer:Buffer.from("# title")}
    ]);
    await page.waitForFunction(()=>document.querySelectorAll(".shared-item").length===3,null,{timeout:45000});
    await shot("files");
    const search=page.locator("#shared-search");
    await search.fill("01.zip");
    assert.equal(await page.locator(".shared-item").count(),1);
    await page.locator(".shared-copy").click();
    const ref=await page.evaluate(()=>navigator.clipboard.readText());
    assert.match(ref,/^rwfile:[0-9a-f]{32}$/);
    await search.fill(ref);
    const download=page.waitForEvent("download");
    await page.locator(".shared-item a").click();
    const file=await download;
    assert.equal(file.suggestedFilename(),name);
    assert.ok(buffer.equals(await fs.readFile(await file.path())));
    await page.keyboard.press("Escape");
    await page.locator("#shared-files").waitFor({state:"hidden"});
    await page.reload();await page.locator("#shared-open").click();
    await page.locator(".shared-item").first().waitFor();
    await shot("reopened");
    if(proof)await page.locator("#shared-files").screenshot({path:path.join(proof,"panel.png")});
    await page.setViewportSize({width:470,height:600});
    assert.ok(await page.locator("#shared-files").evaluate(el=>el.scrollWidth<=el.clientWidth));
    await shot("narrow");
    await page.setViewportSize({width:1180,height:765});
    page.on("dialog",dialog=>dialog.accept());
    for(let i=2;i>=0;i--){
      await page.locator(".shared-delete").first().click();
      await page.waitForFunction(n=>document.querySelectorAll(".shared-item").length===n,i);
    }
    await page.locator(".shared-empty").waitFor();
    if(process.env.REWIRE_LARGE_FILE){
      const source=process.env.REWIRE_LARGE_FILE;
      const digest=async file=>{
        const hash=require("node:crypto").createHash("sha256");
        for await(const block of require("node:fs").createReadStream(file))hash.update(block);
        return hash.digest("hex");
      };
      await page.locator("#shared-pick").setInputFiles(source);
      await page.locator("#shared-cancel").click();
      await page.waitForFunction(()=>document.querySelector("#shared-feedback").textContent.includes("已取消"));
      await page.waitForFunction(()=>!document.querySelector("#shared-add").disabled);
      assert.equal(await page.locator(".shared-item").count(),0);
      await page.locator("#shared-pick").setInputFiles(source);
      await page.locator("#shared-transfer").waitFor();
      await page.locator("#shared-close").click();
      await page.locator("#shared-open").click();
      await page.locator(".shared-item").waitFor({timeout:120000});
      const started=page.waitForEvent("download");
      await page.locator(".shared-item a").click();
      const copy=await started;
      assert.equal(await digest(await copy.path()),await digest(source));
      await page.locator(".shared-delete").click();
      await page.locator(".shared-empty").waitFor();
      console.log("PASS cancel, reopen during upload, whole-file SHA-256", (await fs.stat(source)).size, "bytes");
    }
  }finally{
    if(errors.length)console.error(errors);
    await context.close();
    assert.deepEqual(errors,[]);
  }
}
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.REWIRE_CHROME||undefined});
  try{for(const device of ["desktop","ios","android"])await check(browser,device)}
  finally{await browser.close()}
  console.log("PASS desktop Chrome upload, reference, reload, original download, deletion, no iOS/Android entry");
})().catch(e=>{console.error(e);process.exitCode=1});
