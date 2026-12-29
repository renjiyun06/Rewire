// Offline desktop and mobile regressions. Resources and quota are generated, never fetched from a real agent.
const {fixture,html}=require("./test-web-phone.cjs");
const pw=require("playwright-core"),path=require("node:path"),assert=require("node:assert/strict");

function hostFixture(){
  const normal=window.fetch,gb=1024**3;
  const demo=window.demo={reads:[],mode:"online",version:"v1",name:"工作站"};
  window.fetch=async(url,init)=>{
    const op=init.body&&JSON.parse(init.body);
    if(op?.op!=="web-host"){
      const res=await normal(url,init),data=await res.json();
      for(const g of data.groups)g.agent=demo.name;
      data.groups[0].createBinding=demo.version;
      return {...res,json:async()=>data};
    }
    const id=init.headers["X-Rewire-Session"],linux=id==="node_"+"a".repeat(56),mode=demo.mode;
    demo.reads.push({id,op,url,method:init.method,view:init.headers["X-Rewire-View"]});
    if(mode==="late")await new Promise(resolve=>{
      // Complete after abort to make sure identity is checked after the response too.
      demo.release=resolve;init.signal.addEventListener("abort",()=>demo.aborted=true);
    });
    if(mode==="legacy"||mode==="offline")
      return {ok:false,json:async()=>({id,ok:false,reason:"host-"+mode,agentVersion:"0.22.2"})};
    const history=Array.from({length:31},(_,i)=>[Math.round(24+7*Math.sin(i)+i%5),50+Math.floor(i/5)]);
    history[9]=[null,51];history[30]=[24,56];
    const frame={os:linux?"linux":"windows",history,memory:[18*gb,32*gb],swap:[1.5*gb,8*gb],
      volumes:[["system",[186*gb,500*gb]],["work",[480*gb,1024*gb]]],
      quota:{state:"chatgpt",tag:"AC42E358",remaining:68,updated:1799999999,reset:1800999999}};
    if(!linux){
      frame.history=[[null,45]];frame.memory=null;
      frame.volumes=Array.from({length:10},()=>["data",[2,8]]);
      frame.quota={state:"loggedout",tag:null,remaining:null,updated:null,reset:null};
    }
    if(mode==="stale"){
      frame.swap=[0,0];frame.quota.state="stale";frame.quota.remaining=0;frame.quota.reset=null;
    }
    return {ok:true,json:async()=>({ok:true,id,agentVersion:"0.23.5",frame})};
  };
}

async function run(browser,engine,width,height,desktop=false){
  const context=await browser.newContext({viewport:{width,height},screen:{width,height},isMobile:!desktop,hasTouch:!desktop,
    userAgent:desktop?undefined:"Mozilla/5.0 (iPhone; CPU iPhone OS 18_1) AppleWebKit/605.1.15 Mobile/15E148",serviceWorkers:"block"});
  try{
    const page=await context.newPage(),errors=[];
    page.setDefaultTimeout(4500);
    page.on("pageerror",e=>errors.push(e.message));
    await page.route("**/*",r=>r.request().isNavigationRequest()?r.fulfill({
      contentType:"text/html",headers:{"Content-Security-Policy":process.env.REWIRE_CSP||""},body:html
    }):r.abort());
    await page.addInitScript("("+fixture.toString()+")();("+hostFixture.toString()+")()");
    await page.goto("https://rewire.invalid/");
    const $=s=>page.locator(s),tap=s=>$(s).tap(),visible=s=>$(s).isVisible();
    const proof=async name=>{
      if(process.env.REWIRE_HOST_PROOF)await page.screenshot({path:path.join(process.env.REWIRE_HOST_PROOF,engine+"-"+width+"-"+name+".png")});
    };
    const check=async()=>{
      const issues=await page.evaluate(()=>{
        const issues=[];
        for(const el of document.querySelectorAll("#host-dialog,#host-dialog *,#caption button,.host-more")){
          if(!el.getClientRects().length||el instanceof SVGElement)continue;
          const box=el.getBoundingClientRect();
          if(box.left< -1||box.right>innerWidth+1||el.scrollWidth>el.clientWidth+2)issues.push(el.id||el.className);
        }
        const rect=id=>document.getElementById(id).getBoundingClientRect();
        if(rect("host-dialog").top< -1||rect("host-dialog").bottom>innerHeight+1||rect("host-close").height<44)issues.push("dialog");
        return issues;
      });
      assert.deepEqual(issues,[]);assert.deepEqual(errors,[]);
    };
    const status=$('#group-menu [data-command="host-status"]');
    const first=$(".host-more").first(),second=$(".host-more").nth(1);
    const dots=button=>button.evaluate(b=>[getComputedStyle(b).opacity,getComputedStyle(b).pointerEvents]);
    const showHost=async button=>{
      if(desktop){await button.locator("..").hover();await button.click();await status.click()}
      else{await button.tap();await status.tap()}
      assert.ok(!await visible("#group-menu")&&!await visible("#session-actions"));
    };
    if(desktop){
      const fold=$(".host-fold").first();
      await $("#question").fill("保留桌面草稿");
      await page.mouse.move(510,200);
      assert.deepEqual(await dots(first),["0","none"]);
      await fold.hover();
      assert.deepEqual(await dots(first),["1","auto"]);
      await page.mouse.move(510,200);
      assert.deepEqual(await dots(first),["0","none"]);
      const bounds=await $(".conversation").boundingBox();
      await $("#history").evaluate(el=>el.scrollTop=250);
      await fold.locator(".node-name").click();
      assert.equal(await fold.getAttribute("aria-expanded"),"false");
      await page.mouse.move(510,200);
      assert.deepEqual(await dots(first),["1","auto"],"collapsed current conversation");
      assert.ok(!await $(".session-item").first().isVisible()&&await first.isVisible());
      await fold.locator("svg:not(.host-chevron)").click();
      assert.equal(await fold.getAttribute("aria-expanded"),"true");
      await page.mouse.move(510,200);
      assert.deepEqual(await dots(first),["0","none"],"mouse focus after expanding is not selection");
      await fold.press("Tab");
      assert.ok(await first.evaluate(b=>b===document.activeElement));
      assert.deepEqual(await dots(first),["1","auto"]);
      await fold.locator(".host-chevron").click();
      assert.equal(await fold.getAttribute("aria-expanded"),"false");
      await fold.press("Enter");
      assert.equal(await fold.getAttribute("aria-expanded"),"true");
      await fold.click({position:{x:(await fold.boundingBox()).width-2,y:16}});
      assert.equal(await fold.getAttribute("aria-expanded"),"false");
      assert.equal(await $("#history").evaluate(el=>el.scrollTop),250);
      assert.equal(await $("#question").inputValue(),"保留桌面草稿");
      assert.equal(await $(".node-label button").count(),2);
      assert.equal(await $(".node-label use[href='#rw-pulse'],.node-label use[href='#rw-add']").count(),0);
      assert.equal(await status.locator("use").getAttribute("href"),"#rw-pulse");
      await first.hover();
      await $("#rw-tip").waitFor();
      await $("#history").evaluate(el=>el.dispatchEvent(new Event("scroll")));
      assert.ok(await visible("#rw-tip"));
      assert.equal(await $("#rw-tip").textContent(),"更多操作");
      await first.press("ArrowUp");
      assert.equal(await first.getAttribute("aria-expanded"),"true");
      assert.ok(await status.evaluate(b=>b===document.activeElement));
      assert.deepEqual(await $("#group-menu button:visible").allTextContents(),["新建会话","查看主机状态"]);
      await page.keyboard.press("Escape");
      assert.equal(await first.getAttribute("aria-expanded"),"false");
      assert.ok(await first.evaluate(b=>b===document.activeElement));
      await first.click();
      await $('#group-menu [data-command="session"]').click();
      await $("#appearance-dialog").waitFor();
      assert.equal(await fold.getAttribute("aria-expanded"),"false");
      await $("#appearance-cancel").click();
      assert.equal(await page.evaluate(()=>demo.reads.length),0);
      await showHost(first);await $("#host-resources").waitFor();
      assert.equal(await fold.getAttribute("aria-expanded"),"false");
      assert.equal(await first.getAttribute("aria-current"),"page");
      await proof("collapsed-resources");
      await fold.locator(".node-name").click();
      assert.equal(await fold.getAttribute("aria-expanded"),"true");
      assert.ok(await visible("#host-resources"));
      assert.deepEqual(await $("#host-dialog").boundingBox(),bounds);
      assert.ok(await visible("#session-list"));
      assert.equal(await $("#host-charts svg").count(),2);
      assert.match(await $("#host-quota").innerText(),/68%/);
      await proof("host");
      await $("#picker-open").click();
      assert.ok(!await visible("#session-list")&&await visible("#host-resources"));
      const toggle=await $("#picker-open").boundingBox(),title=await $("#host-title").boundingBox();
      assert.ok(toggle.x+toggle.width<title.x&&Math.abs(toggle.y+toggle.height/2-title.y-title.height/2)<=1);
      await $("#picker-open").click();
      assert.deepEqual(await $("#host-dialog").boundingBox(),bounds);
      await $("#host-back").click();
      assert.equal(await $("#question").inputValue(),"保留桌面草稿");
      await $("#rail-width").press("Home");
      assert.ok(await fold.locator(".node-name").evaluate(el=>el.scrollWidth<=el.clientWidth));
      const boxes=await Promise.all([fold,first].map(b=>b.boundingBox()));
      assert.ok(boxes[0].x+boxes[0].width<=boxes[1].x);
      await proof("narrow-sidebar");
      await $("#rail-width").press("Enter");
      await page.evaluate(()=>{sample.extra=true;demo.mode="late";dispatchEvent(new Event("online"))});
      await second.waitFor();await fold.click();await showHost(first);
      await page.waitForFunction(()=>!!demo.release);
      await page.evaluate(()=>demo.mode="online");
      await showHost(second);await $("#host-resources").waitFor();
      await page.evaluate(()=>demo.release());
      assert.ok(await page.evaluate(()=>demo.aborted));
      assert.match(await $("#host-version").innerText(),/Windows/);
      assert.doesNotMatch(await $("#host-body").innerText(),/AC42E358/);
      assert.equal(await first.getAttribute("aria-current"),null);
      assert.equal(await second.getAttribute("aria-current"),"page");
      await page.mouse.move(400,300);
      assert.deepEqual(await dots(first),["0","none"]);
      assert.deepEqual(await dots(second),["1","auto"]);
      const shades=await $(".node-label").evaluateAll(rows=>rows.map(row=>getComputedStyle(row).backgroundColor));
      assert.notEqual(shades[0],shades[1]);
      await page.setViewportSize({width:710,height});
      await $("#session-list").waitFor({state:"hidden"});
      await $("#picker-open").click();
      assert.ok(await second.evaluate(button=>button===document.activeElement));
      await $("#picker-close").click();
      await page.setViewportSize({width,height});
      await $("#session-list").waitFor();
      await page.keyboard.press("Escape");
      assert.ok(!await visible("#host-dialog"));
      await fold.click();
      await showHost(first);await $("#host-resources").waitFor();
      await $(".session-item").nth(1).click();
      await $("#question:enabled").waitFor();assert.ok(!await visible("#host-dialog"));
      assert.equal(await $("#question").inputValue(),"");
      await $(".session-item").first().click();await $("#question:enabled").waitFor();
      assert.equal(await $("#question").inputValue(),"保留桌面草稿");
      await page.evaluate(()=>{sample.access="read";dispatchEvent(new Event("online"))});
      await $("#question:disabled").waitFor();
      const count=await page.evaluate(()=>demo.reads.length);
      await fold.hover();await first.click();
      assert.deepEqual(await $("#group-menu button:visible").allTextContents(),["查看主机状态"]);
      await status.click();assert.match(await $("#host-note").innerText(),/权限/);
      await $("#host-back").click();
      assert.equal(await page.evaluate(()=>demo.reads.length),count);
      assert.deepEqual(errors,[]);console.log("PASS desktop host",engine,width,height);
      return;
    }
    await $("#phone-host-open:enabled").waitFor();
    await $("#question").fill("保留当前草稿");
    await $("#history").evaluate(node=>node.scrollTop=250);
    assert.equal(await page.evaluate(()=>demo.reads.length),0);
    await tap("#phone-agent");await $("#host-resources").waitFor();
    await check();await proof("host");
    assert.equal(await $("#host-name").textContent(),"工作站");
    assert.equal(await $("#host-version").textContent(),"Linux · 代理 v0.23.5");
    assert.equal(await $("#host-state").textContent(),"在线");
    assert.equal(await $("#host-charts svg").count(),2);
    assert.equal(await $("#host-charts svg").first().locator("circle").count(),2);
    assert.match(await $("#host-charts").textContent(),/CPU24%内存56%18 \/ 32 GB/);
    assert.match(await $("#host-disks").textContent(),/交换区1.5 \/ 8 GB19%系统盘186 \/ 500 GB37%工作区磁盘0.5 \/ 1 TB47%/);
    assert.match(await $("#host-quota").textContent(),/Codex 周额度.*AC42E358.*剩余 68%.*重置.*更新/);
    assert.deepEqual(await page.evaluate(()=>demo.reads[0]),{id:"node_"+"a".repeat(56),op:{op:"web-host"},
      url:"/node/sessions",method:"POST",view:"chat-controls-v1"});
    if(width===390){
      await page.evaluate(()=>demo.mode="stale");
      await page.waitForFunction(()=>document.querySelector("#host-quota").textContent.includes("刷新失败"));
      assert.match(await $("#host-quota").textContent(),/剩余 0%.*重置时间未提供/);
      assert.match(await $("#host-disks").textContent(),/交换区未启用/);
      const visibility=hidden=>page.evaluate(hidden=>{
        Object.defineProperty(document,"hidden",{configurable:true,value:hidden});
        document.dispatchEvent(new Event("visibilitychange"));
        return demo.reads.length;
      },hidden);
      const count=await visibility(true);
      assert.ok(!await visible("#host-resources"));
      await page.waitForTimeout(2150);
      assert.equal(await page.evaluate(()=>demo.reads.length),count);
      await visibility(false);
      await $("#host-resources").waitFor();
      assert.equal(await page.evaluate(()=>demo.reads.length),count+1);
    }
    await tap("#host-close");
    assert.equal(await $("#history").evaluate(node=>node.scrollTop),250);
    assert.equal(await $("#question").inputValue(),"保留当前草稿");
    assert.ok(!await visible("#phone-sheet")&&!await visible("#host-dialog"));
    await tap("#phone-more");await tap("#phone-details");await tap("#sheet-host-open");
    assert.ok(await visible("#host-dialog"));
    await page.keyboard.press("Escape");
    assert.ok(await visible("#phone-sheet")&&!await visible("#host-dialog"));
    await tap("#sheet-close");
    await page.evaluate(()=>{sample.extra=true;demo.mode="late";dispatchEvent(new Event("online"))});
    await tap("#phone-session .session-chevron");
    assert.equal(await $(".host-more").count(),2);
    assert.deepEqual(await dots(first),["1","auto"],"touch keeps direct access to the menu");
    assert.equal(await $(".node-label button").count(),4);await proof("picker");
    await showHost(first);
    await page.waitForFunction(()=>!!demo.release);
    await tap("#host-close");
    assert.equal(await page.evaluate(()=>demo.aborted),true);
    await page.evaluate(()=>demo.mode="online");
    await showHost(second);await $("#host-resources").waitFor();
    await page.evaluate(()=>demo.release());await check();await proof("windows");
    assert.match(await $("#host-name").textContent(),/工作站 · dddd/);
    assert.equal(await $("#host-version").textContent(),"Windows · 代理 v0.23.5");
    assert.match(await $("#host-disks").textContent(),/系统盘暂不可用.*数据盘 10/);
    assert.doesNotMatch(await $("#host-disks").textContent(),/交换区/);
    assert.match(await $("#host-quota").textContent(),/尚未登录/);
    assert.doesNotMatch(await $("#host-body").innerText(),/本机|AC42E358|Linux/);
    await tap("#host-close");assert.ok(await visible("#session-list"));
    await tap("#picker-close");assert.equal(await $("#question").inputValue(),"保留当前草稿");
    await tap("#phone-name");
    await $(".session-item").nth(1).tap();
    await page.waitForFunction(()=>document.getElementById("phone-name").textContent==="会话 02");
    await tap("#phone-host-open");await $("#host-resources").waitFor();
    assert.equal(await page.evaluate(()=>demo.reads.at(-1).id),"node_"+"a".repeat(56));
    await tap("#host-close");assert.equal(await $("#phone-name").innerText(),"会话 02");
    await page.evaluate(()=>{demo.name="很长的主机名".repeat(8);demo.mode="legacy";dispatchEvent(new Event("online"))});
    await tap("#phone-host-open");await check();
    assert.match(await $("#host-note").innerText(),/0.23.0/);
    assert.equal(await $("#host-version").innerText(),"代理 v0.22.2");
    await page.evaluate(()=>{demo.version="v2";demo.mode="offline";dispatchEvent(new Event("online"))});
    await page.waitForFunction(()=>document.getElementById("host-state").textContent==="离线");
    assert.ok(!await visible("#host-resources"));
    await page.evaluate(()=>{demo.version="v3";demo.mode="online";dispatchEvent(new Event("online"))});
    await $("#host-resources").waitFor();await check();
    await page.evaluate(()=>{sample.access="read";dispatchEvent(new Event("online"))});
    await $("#host-resources").waitFor({state:"hidden"});
    assert.doesNotMatch(await $("#host-body").textContent(),/AC42E358|0\.23\.5/);
    await tap("#host-close");
    const count=await page.evaluate(()=>demo.reads.length);
    await tap("#phone-agent");assert.match(await $("#host-note").innerText(),/权限/);
    await tap("#host-close");
    assert.equal(await page.evaluate(()=>demo.reads.length),count);
    assert.equal(await page.evaluate(()=>requests.length),0);
    assert.deepEqual(errors,[]);console.log("PASS phone host",engine,width,height);
  }finally{await context.close()}
}
(async()=>{
  for(const engine of process.argv.length>2?process.argv.slice(2):["chromium","webkit"]){
    const browser=await pw[engine].launch();
    try{
      await run(browser,engine,940,680,true);
      for(const [w,h] of [[390,844],[320,568],[844,390]])await run(browser,engine,w,h);
    }finally{await browser.close()}
  }
})().catch(e=>{console.error(e);process.exitCode=1});
