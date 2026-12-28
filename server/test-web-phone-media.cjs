// Local fixtures only. No device audio, LAN calls, speech service or session writes.
const fs=require("node:fs"),path=require("node:path"),assert=require("node:assert/strict");
const pw=require("playwright-core");
const {html,fixture}=require("./test-web-phone.cjs");

function simulate(){
  const original=window.fetch;
  const messages=new Map(),tracks=new Map();
  window.uploads=[];
  window.fetch=async(url,init)=>{
    if(url!=="/node/sessions")throw Error("unexpected network");
    const key=init.headers["X-Rewire-Session"];
    const packet=JSON.parse(init.body||"null");
    const p=packet||{};
    const headers={get:()=>sample.access};
    const ack=values=>({ok:true,headers,json:async()=>({ok:true,...values})});
    const rows=messages.get(key)||[];
    messages.set(key,rows);
    if(p.op?.startsWith("web-")&&(!key||p.binding!==key))throw Error("binding");
    if(p.op==="web-block"){
      if(window.drop){window.drop=false;throw Error("network")}
      if(init.headers["X-Rewire-Upload"]!=="block-v1"||init.body.length>530000)throw Error("packet size");
      const track=p.request+"/"+p.position;
      const data=atob(p.data),prev=p.offset?tracks.get(track):"";
      if(prev.length!==p.offset)throw Error("wrong offset");
      tracks.set(track,prev+data);
      uploads.push({offset:p.offset,len:data.length,kind:p.kind,position:p.position});
      return ack({next:p.offset+data.length});
    }
    if(p.op==="web-discard")return ack({});
    if(p.op==="web-media"){
      const data=tracks.get(p.asset);
      return ack({data:btoa(data.slice(p.offset,p.offset+393216)),size:data.length,offset:p.offset});
    }
    if(p.op==="web-retry"){
      const item=rows.find(r=>r.id===p.turn);
      if(item?.phase!=="retry")throw Error("wrong retry");
      item.phase="processing";window.retried=p.turn;
    }
    if(p.op==="web-send"){
      window.lastPacket=p;
      if(p.parts.some(x=>x.data))throw Error("unexpected inline bytes");
      const parts=p.parts.map((part,i)=>{
        if(part.kind==="text")return part;
        const id=p.request+"/"+(i+1);
        const raw=tracks.get(id);
        if(raw.length!==part.size)throw Error("incomplete upload");
        if(part.kind==="voice"){
          window.header=[...raw.slice(0,44)].map(x=>x.charCodeAt(0));
          return {...part,id,millis:(raw.length-44)/32,transcript:"不应显示的识别文字"};
        }
        return {...part,id};
      });
      rows.push({question:p.text,request:p.request,id:p.request,parts,state:"completed",answer:"已收到"});
      if(window.simulateRetry){rows.at(-1).phase="retry";window.simulateRetry=false}
      if(window.loseReceipt){window.loseReceipt=false;throw Error("lost reply")}
    }
    const response=await original(url,p.op?.startsWith("web-")?{...init,body:null}:init);
    const data=await response.json();
    if(data.view)data.view.turns.push(...rows);
    return {...response,json:async()=>data};
  };
  window.streams=0;
  window.NativeAudio=window.AudioContext||window.webkitAudioContext;
  // The Windows Playwright WebKit port has no audio back end. Keep its
  // event/DOM tests separate from native capture/playback coverage.
  if(!window.NativeAudio){
    window.Audio=class{
      paused=true;
      async play(){this.paused=false;this.onplay?.()}
      pause(){this.paused=true;this.onpause?.()}
      removeAttribute(){}
      load(){}
    };
  }
  // Inject samples into the Web Audio callback for deterministic pause and
  // resampling checks. Audio playback itself uses the real HTMLAudioElement.
  // Keep the mock alive on WebKit even if it replaces its MediaDevices wrapper.
  Object.defineProperty(navigator,"mediaDevices",{value:{},configurable:true});
  navigator.mediaDevices.getUserMedia=async()=>{
    if(window.denied)throw new DOMException("Denied","NotAllowedError");
    streams++;
    const track={stop:()=>streams--};
    return {getTracks:()=>[track],getAudioTracks:()=>[track]};
  };
  class FakeAudio{
    resume(){return Promise.resolve()}
    close(){return Promise.resolve()}
    createMediaStreamSource(){return {connect(){},disconnect(){}}}
    createScriptProcessor(){
      const node={connect(){},disconnect(){}};
      window.feed=(millis=500)=>{
        const data=new Float32Array(48*millis);
        for(let i=0;i<data.length;i++)data[i]=.08*Math.sin(i*.08);
        node.onaudioprocess({inputBuffer:{sampleRate:48000,getChannelData:()=>data}});
      };
      return node;
    }
  }
  window.AudioContext=FakeAudio;
}

// textContent alone stays intact even when the last digits render as "…".
async function checkDuration(chip,expected){
  const caption=chip.locator("bdi");
  assert.equal(await caption.textContent(),"语音 "+expected);
  const fits=await caption.evaluate(label=>{
    const range=document.createRange();
    range.selectNodeContents(label);
    const text=range.getBoundingClientRect(),box=label.getBoundingClientRect();
    return box.width>0&&text.width<=box.width+.05&&label.scrollWidth<=label.clientWidth;
  });
  assert.ok(fits,"Voice duration must fit without clipping: "+expected);
}

async function run(engine,browser,w,h,desktop=false){
  const context=await browser.newContext({viewport:{width:w,height:h},screen:{width:w,height:h},
    hasTouch:!desktop,isMobile:!desktop,serviceWorkers:"block",acceptDownloads:true,
    userAgent:desktop?undefined:"Mozilla/5.0 (iPhone; CPU iPhone OS 18_4 like Mac OS X) AppleWebKit/605.1.15 EdgiOS/136.0 Mobile/15E148"});
  const page=await context.newPage(),errors=[];
  page.on("pageerror",e=>errors.push(e.message));
  page.setDefaultTimeout(5500);
  const until=async condition=>{
    const start=Date.now();
    while(!await page.evaluate(condition)){
      if(Date.now()-start>6000)throw Error("Timed out "+condition);
      await page.waitForTimeout(40);
    }
  };
  const loc=name=>page.locator("#"+name);
  const click=item=>desktop?item.click():item.tap();
  const tap=name=>click(loc(name));
  const snap=async name=>{
    if(process.env.REWIRE_MEDIA_PROOF)
      await page.screenshot({path:path.join(process.env.REWIRE_MEDIA_PROOF,engine+"-"+w+"-"+name+".png")});
    const bad=await page.evaluate(()=>[...document.querySelectorAll(".compose button,#mixed-editor,#recorder,.mine .sent-part")].filter(el=>{
      const r=el.getBoundingClientRect();return r.width&&((r.right>innerWidth+1||r.left< -1)||
        (el.closest(".compose")&&(r.bottom>innerHeight+1||r.top< -1)));
    }).map(el=>el.id||el.className));
    assert.deepEqual(bad,[]);
    assert.deepEqual(errors,[]);
  };
  try{
    await page.route("**/*",r=>r.request().isNavigationRequest()?r.fulfill({contentType:"text/html",body:html,headers:process.env.REWIRE_CSP?{"Content-Security-Policy":fs.readFileSync(process.env.REWIRE_CSP,"utf8")}:{}}):r.abort());
    await page.addInitScript("("+fixture.toString()+")();("+simulate.toString()+")();");
    await page.goto("https://rewire.invalid/");
    await until(()=>!document.getElementById("attach").disabled);
    const field=loc("question"),editor=loc("mixed-editor");
    const file={name:"项目明细.xlsx",mimeType:"application/octet-stream",buffer:Buffer.alloc(410123,65)};
    const choose=async files=>{
      const chooser=page.waitForEvent("filechooser");
      await tap("attach");await (await chooser).setFiles(files);
    };
    if(desktop){
      const paste=(entries,text="")=>page.evaluate(({entries,text})=>{
        const files=entries.map(name=>new File([name],name,{type:name.endsWith(".png")?"image/png":"text/plain"}));
        const e=new Event("paste",{bubbles:true,cancelable:true});
        Object.defineProperty(e,"clipboardData",{value:{files,getData:key=>key==="text/plain"?text:""}});
        return !document.activeElement.dispatchEvent(e);
      },{entries,text});
      await field.fill("开头替换结尾");
      await field.evaluate(e=>e.setSelectionRange(2,4));
      assert.ok(await paste(["截图.png"],"忽略预览"));
      await editor.waitFor();
      assert.ok(await editor.evaluate(e=>document.activeElement===e));
      assert.ok(await paste(["A.txt","报告.pdf"]));
      assert.ok(await paste([],"插入\r\n两行"));
      assert.equal(await editor.textContent(),"开头截图.pngA.txt报告.pdf插入\n两行结尾");
      assert.equal(await page.evaluate(()=>uploads.length),0);
      await editor.evaluate(e=>e.dispatchEvent(new KeyboardEvent("keydown",{key:"Enter",isComposing:true,bubbles:true})));
      assert.equal(await page.evaluate(()=>uploads.length),0);
      await editor.press("Enter");await editor.waitFor({state:"hidden"});
      assert.deepEqual(await page.evaluate(()=>lastPacket.parts.map(p=>p.text||p.name)),
        ["开头","截图.png","A.txt","报告.pdf","插入\n两行结尾"]);
      if(engine==="chromium"){
        // Native Ctrl+V in a fresh headless profile, using a generated one-pixel PNG.
        await context.grantPermissions(["clipboard-read","clipboard-write"]);
        await field.fill("图片");
        await page.evaluate(async()=>{
          const canvas=document.createElement("canvas");
          canvas.width=canvas.height=1;
          const png=await new Promise(r=>canvas.toBlob(r));
          await navigator.clipboard.write([new ClipboardItem({"image/png":png})]);
        });
        await field.press("Control+v");await editor.waitFor();
        assert.match(await editor.innerText(),/\.png/i);
        await editor.locator(".drop-part").click();
        await field.waitFor();
      }
      await page.evaluate(()=>uploads.length=0);
    }
    await field.fill("前文后文");
    await field.evaluate(e=>e.setSelectionRange(2,2));
    await choose([file]);
    await editor.waitFor();
    assert.equal(await editor.textContent(),"前文项目明细.xlsx后文");
    await tap("voice");
    await until(()=>window.streams===1&&!!window.feed);
    await page.evaluate(()=>feed(1200));await page.waitForTimeout(340);
    await snap("recording");
    assert.equal(await loc("voice-clock").textContent(),desktop?"正在录音 00:01":"00:01");
    assert.equal(await loc("pause-voice").getAttribute("aria-label"),"暂停录音");
    if(!desktop)await tap("phone-more");
    await tap("toggle-pause");await until(()=>sample.control.paused);
    assert.equal(await page.evaluate(()=>streams),1);
    assert.equal(await loc("toggle-pause").getAttribute("aria-label"),"继续会话");
    await tap("pause-voice");
    assert.equal(await page.evaluate(()=>streams),0);
    assert.equal(await loc("pause-voice").getAttribute("aria-label"),"继续录音");
    if(!desktop)await tap("phone-more");
    await tap("toggle-pause");await until(()=>!sample.control.paused);
    assert.equal(await page.evaluate(()=>streams),0);
    assert.ok(await loc("voice-levels").isHidden());
    await snap("paused");
    await tap("pause-voice");await until(()=>streams===1);
    await page.evaluate(()=>feed(500));await tap("finish-voice");
    assert.equal(await page.evaluate(()=>streams),0);
    assert.equal(await editor.textContent(),"前文项目明细.xlsx语音 00:02后文");
    assert.equal(await page.evaluate(()=>uploads.length),0);
    await snap("draft");
    await click(editor.locator("[data-audio] bdi"));
    await until(()=>document.querySelector("#mixed-editor [data-audio] use").getAttribute("href")==="#rw-pause");
    await click(editor.locator("[data-audio] bdi"));
    const switchTo=async index=>{
      if(!await loc("session-list").isVisible())await tap(desktop?"picker-open":"phone-session");
      await click(page.locator("button[data-session]").nth(index));
      await until(()=>!document.getElementById("attach").disabled);
    };
    await switchTo(1);assert.equal(await field.inputValue(),"");
    await switchTo(0);assert.equal(await editor.textContent(),"前文项目明细.xlsx语音 00:02后文");
    await page.evaluate(()=>window.drop=true);
    await tap("send");
    await until(()=>document.getElementById("room-warning").textContent.includes("上传中断"));
    assert.equal(await editor.locator(".sent-part").count(),2);
    await tap("send");await editor.waitFor({state:"hidden"});
    const result=await page.evaluate(()=>({uploads,lastPacket,header}));
    const header=Buffer.from(result.header);
    assert.equal(header.readUInt32LE(24),16000);assert.equal(header.readUInt32LE(40),1700*32);
    assert.equal(result.lastPacket.text,"前文后文");
    assert.deepEqual(result.lastPacket.parts.map(x=>x.kind),["text","file","voice","text"]);
    assert.deepEqual(result.uploads.map(p=>p.offset),[0,393216,0]);
    const history=page.locator(".mine").last();
    assert.equal(await history.locator("p").textContent(),"前文项目明细.xlsx语音 00:02后文");
    await checkDuration(history.locator("[data-audio]"),"00:02");
    assert.ok(!(await loc("history").innerText()).includes("不应显示"));
    await snap("sent");
    await click(history.locator("[data-audio]"));
    await until(()=>[...document.querySelectorAll(".mine [data-audio] use")].at(-1)?.getAttribute("href")==="#rw-pause");
    await click(history.locator("[data-audio]"));
    const download=page.waitForEvent("download");
    await click(history.locator(".sent-part").first());
    const d=await download;
    assert.equal(d.suggestedFilename(),file.name);
    assert.deepEqual(fs.readFileSync(await d.path()),file.buffer);
    await tap("voice");await until(()=>streams===1);await tap("discard-voice");
    assert.equal(await page.evaluate(()=>streams),0);assert.ok(await editor.isHidden());
    await choose([{...file,name:"音频.wav",buffer:Buffer.from("raw")}]);
    assert.equal(await editor.locator("[data-audio]").count(),0);
    await click(editor.locator(".drop-part"));assert.ok(await field.isVisible());
    await field.fill("测试");
    await choose([{...file,name:"A.txt",buffer:Buffer.alloc(0)}]);
    await editor.evaluate(e=>{e.focus();getSelection().collapse(e,e.childNodes.length)});
    await page.keyboard.press("Backspace");
    assert.ok(await field.isVisible());assert.equal(await field.inputValue(),"测试");
    await field.fill("");
    await choose([{...file,buffer:Buffer.alloc(8388609)}]);
    assert.match(await loc("room-warning").innerText(),/8 MiB/);
    await choose(Array.from({length:17},(_,n)=>({...file,name:n+".txt",buffer:Buffer.from("x")})));
    assert.match(await loc("room-warning").innerText(),/16/);
    await page.evaluate(()=>window.denied=true);
    await tap("voice");
    assert.match(await loc("room-warning").innerText(),/麦克风权限/);
    await page.evaluate(()=>window.denied=false);
    await tap("voice");await until(()=>streams===1);
    await page.evaluate(()=>feed(200));await switchTo(1);
    assert.equal(await page.evaluate(()=>streams),0);
    await switchTo(0);
    assert.equal(await editor.textContent(),"语音 00:01");
    await checkDuration(editor.locator("[data-audio]"),"00:01");
    await page.evaluate(()=>{window.loseReceipt=true;window.simulateRetry=true});
    await tap("send");await editor.waitFor({state:"hidden"});
    assert.equal(await page.evaluate(()=>lastPacket.text),"");
    await checkDuration(page.locator(".mine").last().locator("[data-audio]"),"00:01");
    await click(page.locator(".voice-retry button"));
    await until(()=>!!window.retried);
    assert.equal(await page.locator(".voice-retry").count(),0);
    await field.fill("开头");
    await choose([{...file,name:"A.txt",buffer:Buffer.from("A")}]);
    await editor.evaluate(e=>{e.focus();getSelection().collapse(e,e.childNodes.length)});
    await page.keyboard.insertText("追加");
    await page.keyboard.press(desktop?"Shift+Enter":"Enter");
    await page.keyboard.insertText("第二行");
    await choose([{...file,name:"B.pdf",buffer:Buffer.from("B")}]);
    await tap("send");await editor.waitFor({state:"hidden"});
    assert.deepEqual(await page.evaluate(()=>lastPacket.parts.map(p=>p.text||p.name)),["开头","A.txt","追加\n第二行","B.pdf"]);
    if(await page.evaluate(()=>!!NativeAudio)){
      await page.evaluate(()=>{
        window.AudioContext=NativeAudio;
        navigator.mediaDevices.getUserMedia=async()=>{
          const context=new NativeAudio(),osc=context.createOscillator(),dest=context.createMediaStreamDestination();
          osc.connect(dest);osc.start();await context.resume();
          window.fixtureSource=context;
          return dest.stream;
        };
      });
      await tap("voice");
      await until(()=>document.getElementById("voice-clock").textContent.endsWith("00:01"));
      await tap("finish-voice");
      await editor.waitFor();
      assert.match(await editor.textContent(),/语音 00:0[12]/);
      await page.evaluate(()=>fixtureSource.close());
      await click(editor.locator(".drop-part"));
      console.log("PASS native Web Audio capture via synthesized stream",engine);
    }else console.log("Using simulated audio transport on port without Web Audio",engine);
    await page.evaluate(()=>{sample.access="read";window.dispatchEvent(new Event("online"))});
    await until(()=>document.getElementById("attach").disabled);
    assert.ok(await loc("voice").isDisabled());
    await page.goto("http://rewire.invalid/");
    await until(()=>!document.getElementById("voice").disabled);
    await tap("voice");
    assert.match(await loc("room-warning").textContent(),/HTTPS/);
    assert.equal(await page.evaluate(()=>streams),0);
    assert.equal(await loc("room-warning").locator("a").count(),1);
    assert.deepEqual(errors,[]);
    console.log("PASS",desktop?"desktop media and paste":"phone media",engine,w,h);
  }catch(err){
    console.error("failure",engine,w,errors,await loc("room-warning").textContent().catch(()=>""));
    if(process.env.REWIRE_MEDIA_PROOF)await page.screenshot({path:path.join(process.env.REWIRE_MEDIA_PROOF,engine+"-"+w+"-failed.png")});
    throw err;
  }finally{await context.close()}
}
(async()=>{
  for(const engine of process.argv.length>2?process.argv.slice(2):["chromium","webkit"]){
    const browser=await pw[engine].launch({headless:true});
    try{
      await run(engine,browser,940,680,true);
      await run(engine,browser,engine==="webkit"?390:320,engine==="webkit"?844:568);
    }
    finally{await browser.close()}
  }
})().catch(e=>{console.error(e);process.exitCode=1});
