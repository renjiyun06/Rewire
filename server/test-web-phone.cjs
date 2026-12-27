// Offline touch/keyboard regression. Playwright Core, with its Chromium and WebKit builds.
// All requests are handled by the fixture, including when checking a downloaded HTML file.
const fs=require("node:fs"),path=require("node:path"),assert=require("node:assert/strict");
const pw=require("playwright-core");
const source=fs.readFileSync(path.join(__dirname,"src/Rewire-Home/RwHomePage.class.st"),"utf8").replaceAll("\r\n","\n");
const method=name=>source.split("RwHomePage class >> "+name+" [\n    ^ '")[1].split("'\n]\n\n{ #category")[0].replaceAll("''","'");
const html=process.env.REWIRE_FIXTURE_HTML?fs.readFileSync(process.env.REWIRE_FIXTURE_HTML,"utf8"):
  '<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">'+source.match(/<meta name="viewport"[^>]+>/)[0]+
  '<style>'+method("styles")+'\n'+method("chatStyles")+'</style></head><body>'+method("icons")+
  method("layout").replace("@CHAT@",()=>method("chatLayout"))+'<script>'+method("script")+'\n'+method("chatScript")+'</script></body></html>';
function fixture(){
  const entry=(key,name)=>({id:"node_"+key.repeat(56),name,icon:"chat",main:key==="a",online:true,appearanceVersion:0});
  const entries=[entry("a","产品发布 · "+"很长的会话名称".repeat(8)),entry("b","会话 02")];
  const group={agent:"研发中心的工作电脑-"+"x".repeat(48),ready:true,local:true,sessions:entries,createBinding:"computer-a"};
  const remote={...group,local:false,sessions:[{...entry("d","会话 01"),main:true}],createBinding:"computer-d"};
  const call={at:Math.floor(Date.now()/1000)-125,state:"running",source:"网页对话",summary:"检查日志"+"和发布记录".repeat(12),id:"abc",selector:"replyTo:"};
  const control={version:"c",supported:true,online:true,paused:false,busy:true,currentCall:call,waitingCalls:[call]};
  const model="gpt-6.3-astra",execution={current:{model,effort:"xhigh",fast:true},serial:1,
    options:[{id:model,efforts:["high","xhigh"],fast:true},{id:"gpt-6.2-sol",efforts:["high"],fast:false}]};
  const turns=Array.from({length:20},(_,i)=>({question:"第 "+(i+1)+" 条消息",state:"completed",answer:"一段用于检查滚动位置的回复。".repeat(6)}));
  turns[0].question="旧转录";
  turns[0].parts=[
    {kind:"text",text:"前"},
    {kind:"voice",millis:1001,transcript:"旧转录"},
    {kind:"voice",millis:3601000,corrected:"旧纠正稿"},
    {kind:"text",text:"后\n"},
    {kind:"file",name:"很长的附件名称".repeat(9)+".xlsx"}
  ];
  const profile={current:{model,effort:"high",fast:false},serial:0,options:[execution.options[0],{...execution.options[1],efforts:["high","xhigh"],fast:true}]};
  window.requests=[];
  window.sample={control,execution,usage:{used:21000,window:100000},access:"write"};
  window.fetch=async(url,init)=>{
    if(url!=="/node/sessions")throw Error("Unexpected URL");
    let id=init.headers["X-Rewire-Session"];
    if(init.body){
      const p=JSON.parse(init.body);window.requests.push(p);
      if(p.op==="pause"||p.op==="resume"){
        control.paused=p.op==="pause";control.version+="x";call.state=control.paused?"suspended":"running";
      }else if(p.op==="create-session"){
        if(id!==remote.sessions[0].id||p.binding!==remote.createBinding)throw Error("Wrong computer");
        const created={...entry("c",p.name),icon:p.icon,appearanceVersion:1};
        remote.sessions.push(created);id=created.id;
      }else if(p.op==="configure"){
        const config=id===remote.sessions[1]?.id?profile:execution;
        config.current=p.settings;config.serial++;
      }else if(p.text)turns.push({question:p.text,request:p.request,state:"completed",answer:"已收到"});
    }
    const view=id?{id,control,execution,binding:id,revision:"r1",turns,stored:true,canStartContext:true,contextUsage:sample.usage}:null;
    if(view&&id===remote.sessions[1]?.id){view.turns=[];view.execution=profile}
    return {ok:true,headers:{get:k=>k==="X-Rewire-Access"?sample.access:"lan"},json:async()=>JSON.parse(JSON.stringify({groups:sample.extra?[group,remote]:[group],view}))};
  };
}
async function run(browser,engine,width,height,phone){
  const ctx=await browser.newContext({viewport:{width,height},screen:{width,height},hasTouch:phone,
    isMobile:phone,userAgent:phone?"Mozilla/5.0 (iPhone; CPU iPhone OS 18_1) AppleWebKit/605.1.15 Mobile/15E148":undefined,
    serviceWorkers:"block"});
  try{
    const page=await ctx.newPage(),errors=[];
    page.on("pageerror",e=>errors.push(e.message));
    page.setDefaultTimeout(3500);
    page.on("dialog",d=>d.dismiss());
    await page.route("**/*",r=>r.request().isNavigationRequest()?r.fulfill({contentType:"text/html",body:html}):r.abort());
    await page.addInitScript(fixture);
    await page.goto("https://rewire.invalid/");
    const loc=key=>page.locator("#"+key),visible=key=>loc(key).isVisible();
    const click=key=>phone?loc(key).tap():loc(key).click();
    const check=async name=>{
      const issue=await page.evaluate(()=>{
        const vw=innerWidth,vh=innerHeight,problems=[];
        if(document.documentElement.scrollWidth>vw+1)problems.push("page overflow");
        for(const item of document.querySelectorAll("main button,dialog[open],.sheet-body,.writebox,#history,#caption,#question,#phone-info,.session-strip")){
          if(!item.getClientRects().length ||(document.querySelector("dialog[open]")&&!item.closest("dialog")))continue;
          const r=item.getBoundingClientRect();
          if(r.x< -1||r.right>vw+1||item.scrollWidth>item.clientWidth+2)problems.push([item.id||item.className,r.x,r.right,item.scrollWidth,item.clientWidth]);
          if(item.matches("dialog,.writebox,.media-tool,#caption,#send,#question,#show-calls,#toggle-pause,#phone-usage,#phone-model,#hide-calls")&&(r.top< -1||r.bottom>vh+1))problems.push([item.id,r.y,r.bottom,vh]);
        }
        return problems;
      });
      assert.deepEqual(issue,[],name+" overflow "+JSON.stringify(issue));
      assert.deepEqual(errors,[]);
    };
    await loc("history").locator(".bubble").first().waitFor({state:"attached"});
    const mixed=await loc("history").locator(".mine>p").first().evaluate(p=>{
      const box=p.getBoundingClientRect();
      return {text:p.textContent,plain:p.innerHTML,parts:[...p.querySelectorAll(".sent-part")].map(el=>{
        const r=el.getBoundingClientRect();
        return [r.left-box.left,r.right-box.right,r.top-box.top,r.width];
      })};
    });
    assert.ok(mixed.text.startsWith("前语音 00:02语音 01:00:01后\n")&&mixed.text.endsWith(".xlsx"));
    assert.ok(!/旧转录|旧纠正稿/.test(mixed.plain));
    assert.equal(mixed.parts.length,3);
    for(const [left,right,top,w] of mixed.parts)assert.ok(left>=-1&&right<=1&&top>=-1&&w>10,JSON.stringify(mixed.parts));
    assert.ok(mixed.parts[2][2]>mixed.parts[1][2]);
    assert.equal(await visible("phone-session"),phone);
    assert.equal(await page.locator("a[download]").count(),phone?0:1);
    if(!phone)assert.equal(await page.locator(".picker-foot a[download]").count(),1);
    assert.equal(await visible("phone-config"),phone);
    assert.equal(await page.locator(".privacy").count(),0);
    assert.doesNotMatch(await loc("session").innerText(),/局域网内|请勿发送密码或密钥/);
    const tools=page.locator(".send-row button.media-tool");
    assert.equal(await tools.count(),2);
    for(const [i,glyph] of ["#rw-add","#rw-mic"].entries()){
      const tool=tools.nth(i);
      assert.ok(await tool.isVisible());
      assert.equal(await tool.isDisabled(),false);
      assert.equal(await tool.getAttribute("aria-label"),i?"语音输入":"添加附件");
      assert.equal(await tool.locator("use").getAttribute("href"),glyph);
      assert.ok(await tool.locator("svg").evaluate(icon=>icon.getBBox().width>0&&icon.getBBox().height>0));
    }
    const manage=async()=>{
      const tap=async item=>phone?item.tap():item.click();
      const picker=async()=>{if(!await loc("session-list").isVisible())await click("picker-open")};
      const checkEditorPosition=async()=>{
        const box=await loc("appearance-dialog").boundingBox();
        const details=JSON.stringify({phone,width,height,box});
        assert.ok(Math.abs(box.x*2+box.width-width)<2,details);
        if(phone){
          assert.ok(Math.abs(box.y+box.height-height)<1.5&&box.width<=540,details);
        }else{
          assert.ok(Math.abs(box.y*2+box.height-height)<2&&box.y>=11,details);
          assert.ok(Math.abs(box.width-Math.min(384,width-24))<1.5,details);
        }
        assert.ok(await loc("appearance-save").evaluate(button=>{
          const r=button.getBoundingClientRect();
          return document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)===button;
        }));
      };
      const checkEditor=async title=>{
        assert.equal(await loc("appearance-title").textContent(),title);
        assert.equal(await page.evaluate(()=>document.activeElement.id),"appearance-title");
        assert.ok(await loc("appearance-name").evaluate(field=>field.selectionStart===field.selectionEnd));
        await checkEditorPosition();
      };
      await loc("question").fill("留在原会话");
      const edit=async()=>{
        await click(phone?"phone-more":"edit-session");
        if(phone)await click("menu-appearance");
        await checkEditor("名称和图标");
      };
      await edit();
      await click("appearance-more");
      await loc("appearance-body").evaluate(body=>{body.scrollTop=body.scrollHeight});
      await check("expanded edit");
      await checkEditorPosition();
      await page.mouse.click(2,2);
      assert.ok(!await visible("appearance-dialog"));
      await edit();await page.keyboard.press("Escape");
      assert.ok(!await visible("appearance-dialog"));
      assert.equal(await loc("question").inputValue(),"留在原会话");
      await page.evaluate(()=>{sample.extra=true;window.dispatchEvent(new Event("online"))});
      await picker();
      const add=page.locator(".create-session").nth(1);
      await add.waitFor();
      assert.match(await add.getAttribute("aria-label"),/新建会话/);
      if(phone)assert.ok((await add.boundingBox()).width>=44);
      assert.ok(await add.locator("svg").evaluate(svg=>svg.getBBox().width>0));
      await tap(add);
      await checkEditor("新建会话");
      await click("appearance-more");await checkEditorPosition();
      await click("appearance-more");await checkEditorPosition();
      assert.equal(await loc("appearance-name").inputValue(),"会话 02");
      await click("appearance-name");
      assert.equal(await page.evaluate(()=>document.activeElement.id),"appearance-name");
      await loc("appearance-name").fill("新会话");
      if(phone){
        const previous=await page.evaluate(()=>{
          const root=document.documentElement,old=root.style.getPropertyValue("--phone-height");
          root.style.setProperty("--phone-height","260px");root.style.setProperty("--phone-top","24px");
          return old;
        });
        const box=await loc("appearance-dialog").boundingBox();
        assert.ok(box.y>=23&&Math.abs(box.y+box.height-284)<1.5,"sheet sits above software keyboard");
        const save=await loc("appearance-save").boundingBox();
        assert.ok(save.y+save.height<=285&&save.y>=24,"save button stays above keyboard");
        await page.evaluate(old=>{
          document.documentElement.style.setProperty("--phone-height",old);
          document.documentElement.style.setProperty("--phone-top","0px");
        },previous);
      }
      await tap(page.locator("#appearance-icons button").nth(1));
      const icon=await page.locator('#appearance-icons [aria-pressed="true"]').getAttribute("data-icon");
      await check("create");
      await click("appearance-save");
      assert.ok(!await visible("appearance-dialog"));
      assert.equal(await loc(phone?"phone-name":"room-title").textContent(),"新会话");
      assert.equal(await loc("question").inputValue(),"");
      assert.equal(await page.evaluate(()=>sessionStorage.getItem("rewire.tab.session.v1")),"node_"+"c".repeat(56));
      assert.deepEqual(await page.evaluate(()=>requests.at(-1)),{op:"create-session",binding:"computer-d",name:"新会话",icon});
      await click(phone?"phone-model":"model");
      await click("models");await click("option-1");await click("efforts");await click("option-1");
      await click("switch-fast");await click("save-options");
      assert.deepEqual(await page.evaluate(()=>requests.at(-1)),{op:"configure",binding:"node_"+"c".repeat(56),serial:0,
        settings:{model:"gpt-6.2-sol",effort:"xhigh",fast:true}});
      await picker();await tap(add);
      await loc("appearance-name").fill("新会话");
      assert.equal(await loc("appearance-save").textContent(),"打开会话");
      await click("appearance-save");
      assert.equal(await page.evaluate(()=>requests.filter(r=>r.op==="create-session").length),1);
      await loc("question").fill("  新会话草稿\n第二行🙂");
      await loc("question").evaluate(input=>input.setSelectionRange(2,5));
      await picker();
      const items=page.locator(".session-item");
      assert.equal(await items.first().locator(".draft-flag").textContent(),"草稿");
      await tap(items.first());
      assert.equal(await loc("question").inputValue(),"留在原会话");
      await picker();
      assert.equal(await items.last().locator(".draft-flag").textContent(),"草稿");
      assert.ok(await items.last().evaluate(button=>button.scrollWidth<=button.clientWidth+1));
      await tap(items.last());
      assert.equal(await loc("question").inputValue(),"  新会话草稿\n第二行🙂");
      await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(resolve)));
      assert.deepEqual(await loc("question").evaluate(input=>[input.selectionStart,input.selectionEnd]),[2,5]);
      await picker();await tap(items.first());
      assert.equal(await loc("question").inputValue(),"留在原会话");
      assert.deepEqual(errors,[]);
    };
    if(!phone){
      assert.equal(await page.locator("#caption details").count(),0);
      assert.ok(await visible("picker-open")&&await visible("room-title")&&await visible("model"));
      assert.ok(!await visible("presence"));
      const header=async()=>{
        const boxes=await page.evaluate(()=>{
          const rect=s=>document.querySelector(s).getBoundingClientRect().toJSON();
          return [".room-head","#room-title","#edit-session","#model","#usage","#toggle-pause","#history"].map(rect);
        });
        const [bar,title,pencil,model,usage,pause,history]=boxes;
        assert.equal(bar.top,0);
        assert.equal(bar.height,40);
        assert.ok(await loc("picker-open").evaluate(button=>{
          const rect=s=>document.querySelector(s).getBoundingClientRect();
          const b=button.getBoundingClientRect(),x=b.x+b.width/2,y=b.y+b.height/2;
          const rail=rect(".picker-head"),open=rail.width>0;
          return button.getAttribute("aria-expanded")===String(open)&&
            button.contains(document.elementFromPoint(x,y))&&Math.abs(y-rect(".room-head").height/2)<=1&&
            (open?rect(".picker-head h2").right<b.left&&b.right<rail.right:b.left>=0&&b.right<rect(".room-head").left);
        }),"sidebar toggle is reachable beside the wordmark or before the conversation title");
        assert.equal(history.top,bar.bottom);
        for(const r of [title,pencil,model,usage,pause]){
          assert.ok(r.width>10&&r.left>=bar.left-1&&r.right<=bar.right+1&&r.top>=bar.top&&r.bottom<=bar.bottom,JSON.stringify(boxes));
        }
        assert.ok(title.right<=pencil.left&&pencil.right<=model.left&&model.right<=usage.left&&usage.right<=pause.left);
        assert.ok(pencil.left-title.right<=5);
      };
      await header();
      if(width>=740){
        await loc("rail-width").press("Home");await header();
        await loc("rail-width").press("End");await header();
        await loc("rail-width").press("Enter");
        await click("picker-open");await header();
        assert.equal(await loc("header-waiting").innerText(),"排队 1");
        await loc("picker-open").press("Enter");await header();
        assert.ok(!await visible("header-waiting"));
      }else{
        await click("picker-open");
        assert.ok(await visible("picker-close")&&!await visible("caption"));
        await page.keyboard.press("Escape");
        assert.ok(await loc("picker-open").evaluate(b=>document.activeElement===b));
        await header();
      }
      await click("model");
      const panel=await loc("model-panel").boundingBox();
      assert.ok(panel.x>=0&&panel.x+panel.width<=width&&panel.y+panel.height<=height);
      await page.keyboard.press("Escape");
      await loc("question").fill("  桌面消息  \n");await loc("question").press("Enter");
      assert.equal(await page.evaluate(()=>requests[0].text),"  桌面消息  \n");
      await manage();
      console.log("PASS desktop",engine,width,height);return;
    }
    assert.ok(!await visible("room-title")&&!await visible("model"));
    await check("header");
    const caption=await loc("caption").innerText();
    assert.doesNotMatch(caption,/处理中/);
    assert.ok(!await visible("presence"));
    assert.ok(await loc("caption").evaluate(bar=>{
      const box=s=>bar.querySelector(s).getBoundingClientRect(),mid=r=>r.top+r.height/2;
      const bounds=bar.getBoundingClientRect(),name=box("#phone-name"),agent=box("#phone-agent");
      const arrow=box("#phone-session>svg"),host=box("#phone-host-open"),more=box("#phone-more");
      return bounds.height===48&&box("#phone-session").height>=44&&host.height>=44&&name.width>agent.width&&agent.width>40&&
        [box("#picker-open"),name,agent,arrow,more].every(r=>Math.abs(mid(r)-mid(bounds))<=1)&&
        name.right<=arrow.left&&arrow.right<=host.left&&host.right<=more.left;
    }),"long session and agent names share one line without obscuring the controls");
    assert.ok(await visible("phone-fast")&&await visible("phone-effort"));
    assert.equal(await loc("phone-model-name").textContent(),"6.3 Astra");
    assert.equal(await loc("phone-percent").textContent(),"21.0%");
    const checkConfig=async fast=>{
      const layout=await page.evaluate(()=>{
        const rect=id=>document.getElementById(id).getBoundingClientRect();
        const effort=document.getElementById("phone-effort"),speed=document.getElementById("phone-fast");
        const divider=getComputedStyle(speed,"::before");
        return {
          marker:getComputedStyle(effort,"::before").content,
          gap:rect("phone-effort").left-rect("phone-model-name").right,
          space:rect("phone-usage").left-rect("phone-model").right,
          left:rect("phone-model").left-rect("phone-config").left,
          right:rect("phone-config").right-rect("phone-usage").right,
          fast:speed.hidden?null:[rect("phone-fast").left-rect("phone-effort").right,divider.width,divider.height,getComputedStyle(speed).gap]
        };
      });
      assert.ok(["none","normal"].includes(layout.marker));
      assert.ok(Math.abs(layout.gap-4)<1&&layout.space>=4&&Math.abs(layout.left)<1&&Math.abs(layout.right)<1,JSON.stringify(layout));
      assert.deepEqual(layout.fast,fast?[8,"1px","12px","8px"]:null);
    };
    await checkConfig(true);
    assert.ok(!await visible("toggle-pause"));
    assert.equal(await loc("phone-caption").locator("#toggle-pause").count(),0);
    const toggleSession=async label=>{
      await click("phone-more");
      await loc("toggle-pause").waitFor();
      assert.equal(await loc("toggle-pause").getAttribute("aria-label"),label);
      assert.equal(await loc("toggle-pause").textContent(),label);
      await click("toggle-pause");
      assert.ok(!await visible("phone-sheet"));
    };
    assert.deepEqual(await page.locator(".send-row button").evaluateAll(items=>items.map(b=>b.id)),["attach","voice","send"]);
    assert.ok(await page.evaluate(()=>{
      const box=key=>document.getElementById(key).getBoundingClientRect();
      const [add,mic]=Array.from(document.querySelectorAll(".send-row .media-tool"),b=>b.getBoundingClientRect());
      const grip=box("show-calls"),more=box("phone-more"),send=box("send");
      const editor=document.querySelector(".writebox").getBoundingClientRect();
      const bar=getComputedStyle(document.getElementById("show-calls"),"::before");
      return box("phone-session").right<=more.left&&grip.width>=88&&grip.height>=24&&
        Math.abs(grip.x+grip.width/2-editor.x-editor.width/2)<1&&grip.bottom<=box("question").top&&
        bar.width==="38px"&&bar.height==="4px"&&box("phone-processing").bottom<=editor.top&&
        box("question").bottom<=add.top&&box("question").width>=box("phone-config").width-12&&
        add.right<=box("send-note").left&&box("send-note").right<=mic.left&&
        mic.right<=send.left&&send.left-mic.right<=8&&mic.y===send.y&&mic.width>=44&&send.width>=44&&
        box("phone-config").top>=box("send").bottom&&
        box("phone-model-name").width>45;
    }),"model, usage, queue handle and voice/send alignment");
    assert.ok(await visible("phone-processing")&&!await visible("activity")&&await visible("show-calls"));
    assert.equal(await loc("phone-processing").innerText(),"正在处理…");
    assert.equal(await loc("phone-headline").getAttribute("role"),"status");
    assert.ok(await loc("phone-progress-toggle").isDisabled()&&!await visible("phone-elapsed"));
    assert.equal(await loc("call-queue").locator('[role="tab"]').count(),0);
    const drag=async(key,dy)=>{
      const r=await loc(key).boundingBox(),x=r.x+r.width/2,y=r.y+r.height/2;
      await page.mouse.move(x,y);
      await page.mouse.down();
      await page.mouse.move(x,y+dy,{steps:6});
      await page.mouse.up();
    };
    await drag("show-calls",-45);
    assert.ok(await visible("call-queue")&&await visible("hide-calls")&&!await visible("show-calls"));
    assert.equal(await loc("call-count").innerText(),"1");
    assert.match(await loc("queue-rows").innerText(),/检查日志/);
    await drag("hide-calls",45);
    assert.ok(!await visible("call-queue")&&await visible("show-calls"));
    await click("phone-usage");assert.ok(await visible("usage-panel")&&!await visible("sheet-back"));
    assert.ok(await loc("new-context").isDisabled());await click("sheet-close");
    await click("phone-model");assert.ok(await visible("models")&&!await visible("sheet-back"));
    await click("models");await click("sheet-back");await click("cancel-options");
    assert.ok(!await visible("phone-sheet"));
    await click("phone-session");await check("sheet");
    assert.ok(await visible("presence"));
    assert.equal(await loc("presence").innerText(),"处理中");
    assert.equal(await loc("sheet-name").textContent(),await loc("phone-name").textContent());
    assert.equal(await loc("sheet-agent").textContent(),await loc("phone-agent").textContent());
    assert.ok(await visible("effort")&&await visible("fast")&&await visible("model-title"));
    assert.ok(await loc("model").evaluate(b=>b.scrollHeight<=b.clientHeight+1),"session details show both model rows");
    assert.equal(await loc("percent").textContent(),"21.0%");
    await click("usage");await check("usage");await click("sheet-back");
    await click("model");await check("editor");await click("models");
    assert.equal(await loc("sheet-title").textContent(),"模型");
    assert.ok(!await visible("back-options"));
    await click("sheet-back");assert.ok(await visible("models"));
    await click("models");await click("option-1");
    await click("efforts");await click("sheet-back");
    assert.match(await loc("models").textContent(),/6\.2 Sol/);
    assert.equal(await page.evaluate(()=>requests.length),0);
    await click("save-options");await check("saved");await click("sheet-close");
    assert.equal(await page.evaluate(()=>requests[0].settings.model),"gpt-6.2-sol");
    assert.equal(await loc("phone-model-name").textContent(),"6.2 Sol");
    assert.ok(!await visible("phone-fast"));
    await checkConfig(false);
    await click("phone-more");await click("menu-appearance");
    assert.ok(await visible("appearance-dialog")&&!await visible("phone-sheet"));
    await click("appearance-close");
    await toggleSession("暂停会话");
    assert.match(await loc("presence").textContent(),/已暂停 · 待续/);
    assert.equal(await loc("caption").innerText(),caption);
    assert.equal(await loc("send-note").innerText(),"会话已暂停");
    assert.ok(!await visible("phone-processing"));
    await click("show-calls");assert.ok(await visible("call-queue"));await check("queue");await click("hide-calls");
    await toggleSession("继续会话");
    assert.equal(await loc("send-note").innerText(),"");
    assert.ok(await visible("phone-processing"));
    await click("phone-more");await check("actions");
    assert.deepEqual(await loc("phone-actions").locator("button,a").evaluateAll(rows=>rows.map(item=>item.id)),["toggle-pause","menu-appearance","install"]);
    await click("install");
    assert.ok(await visible("install-help")&&!await visible("phone-sheet"));
    await loc("install-help").locator("button").tap();
    assert.ok(!await visible("install-help"));
    await click("picker-open");await check("picker");assert.ok(!await visible("caption"));
    await click("picker-close");
    const field=loc("question");
    await field.fill("第一行");await field.press("Enter");await field.pressSequentially("test");
    assert.equal(await field.inputValue(),"第一行\ntest");assert.equal(await page.evaluate(()=>requests.length),3);
    await loc("history").evaluate(el=>{el.scrollTop=250});
    const resize=async height=>{
      await page.setViewportSize({width,height});
      await page.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>requestAnimationFrame(r)))));
    };
    await resize(Math.max(265,height-300));await check("keyboard");
    assert.ok(Math.abs(await loc("history").evaluate(el=>el.scrollTop)-250)<2);
    await click("show-calls");await check("keyboard queue");
    assert.ok(await page.evaluate(()=>document.getElementById("call-queue").getBoundingClientRect().bottom<=
      document.getElementById("question").getBoundingClientRect().top),"queue leaves draft visible");
    assert.ok(await loc("hide-calls").evaluate(b=>{
      const box=b.getBoundingClientRect();
      return document.elementFromPoint(box.x+box.width/2,box.y+box.height/2)===b;
    }),"queue can be closed even with keyboard and a draft");
    await click("hide-calls");
    assert.equal(await field.inputValue(),"第一行\ntest");
    await resize(height);
    assert.ok(Math.abs(await loc("history").evaluate(el=>el.scrollTop)-250)<2);
    await field.focus();
    await loc("history").evaluate(el=>{el.scrollTop=el.scrollHeight});
    await resize(Math.max(265,height-300));
    assert.ok(await loc("history").evaluate(el=>el.scrollHeight-el.clientHeight-el.scrollTop<3),"follow last message");
    assert.ok(await page.evaluate(()=>innerHeight-document.getElementById("phone-config").getBoundingClientRect().bottom<12),"keep configuration by the keyboard");
    await resize(height);await click("send");
    assert.equal(await page.evaluate(()=>requests[3].text),"第一行\ntest");
    await check("send");
    await page.evaluate(()=>{
      Object.assign(sample.control,{currentCall:null,paused:true,waitingCalls:[...sample.control.waitingCalls,...sample.control.waitingCalls]});
      sample.usage=null;window.dispatchEvent(new Event("online"));
    });
    assert.equal(await loc("phone-percent").textContent(),"—");
    assert.ok(!await visible("phone-processing"));
    assert.match(await loc("presence").textContent(),/已暂停.*排队 2/s);
    await click("show-calls");assert.equal(await loc("call-count").textContent(),"2");
    await click("hide-calls");
    await page.evaluate(()=>{
      Object.assign(sample.control,{busy:false,paused:false,waitingCalls:[]});
      sample.usage={used:98800,window:100000};window.dispatchEvent(new Event("online"));
    });
    assert.ok(!await visible("phone-processing")&&!await visible("call-queue")&&await visible("show-calls"));
    assert.equal(await loc("caption").innerText(),caption);
    await click("show-calls");
    assert.equal(await loc("queue-rows").textContent(),"没有正在处理或排队的调用。");
    assert.ok(!await visible("call-count"));
    await click("hide-calls");
    assert.equal(await loc("phone-percent").textContent(),"98.8%");
    await click("phone-usage");await click("new-context");assert.ok(await visible("context-dialog"));await click("context-cancel");
    await toggleSession("暂停会话");assert.equal(await page.evaluate(()=>requests.at(-1).op),"pause");
    await toggleSession("继续会话");assert.equal(await page.evaluate(()=>requests.at(-1).op),"resume");
    await manage();
    await page.evaluate(()=>{sample.access="read";window.dispatchEvent(new Event("online"))});
    assert.equal(await page.locator(".create-session").count(),0);
    await click("phone-more");
    assert.ok(!await visible("toggle-pause")&&await loc("send").isDisabled());
    await click("sheet-close");
    await click("phone-model");assert.ok(await loc("models").isDisabled()&&!await visible("save-options"));
    await click("sheet-close");await check("read only");
    console.log("PASS phone",engine,width,height);
  }finally{await ctx.close()}
}
module.exports={fixture,html};
if(require.main===module)(async()=>{
  for(const engine of process.argv.length>2?process.argv.slice(2):["chromium","webkit"]){
    const browser=await pw[engine].launch({headless:true});
    try{
      for(const [width,height,phone] of [[320,568,true],[390,844,true],[844,390,true],[430,932,true],[390,844,false],[740,535,false],[1280,768,false]]){
        try{await run(browser,engine,width,height,phone)}catch(e){console.error(engine,width,height);throw e}
      }
    }finally{await browser.close()}
  }
})().catch(e=>{console.error(e);process.exitCode=1});
