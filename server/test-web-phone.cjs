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
  window.sample={group,control,execution,usage:{used:21000,window:100000},access:"write"};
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
    // Touch browsers may still match :hover after scrolling or tapping.
    const checkHover=async item=>{
      const colors=()=>item.evaluate(b=>[getComputedStyle(b).backgroundColor,getComputedStyle(b).color,
        getComputedStyle(b.parentElement).backgroundColor]);
      await page.mouse.move(1,1);
      const idle=await colors();
      await item.hover();
      assert.ok(await item.evaluate(b=>b.matches(":hover")));
      if(phone)assert.deepEqual(await colors(),idle,"touch hover changed "+item);
      else assert.notDeepEqual(await colors(),idle,"mouse hover missing on "+item);
    };
    const checkPress=async(item,delayed)=>{
      const states=await item.evaluate(async (button,delayed)=>{
        const box=button.getBoundingClientRect(),x=box.left+box.width/2,y=box.top+box.height/2;
        const pointer=(type,dx=0)=>button.dispatchEvent(new PointerEvent(type,{
          pointerType:"touch",pointerId:71,isPrimary:true,button:0,clientX:x+dx,clientY:y,bubbles:true,cancelable:true
        }));
        const color=getComputedStyle(button).backgroundColor;
        const state=()=>[Number(getComputedStyle(button).opacity)<1,getComputedStyle(button).backgroundColor===color];
        const wait=()=>new Promise(done=>setTimeout(done,110));
        const native=pointer("pointerdown"),down=state();
        if(delayed)await wait();
        const held=state();
        pointer("pointermove",delayed?12:box.width);
        const moved=state();
        pointer("pointerup");
        pointer("pointerdown");pointer("pointercancel");
        if(delayed)await wait();
        const cancelled=state();
        pointer("pointerdown");pointer("pointerup");
        return {native,down,held,moved,cancelled,released:state()};
      },delayed);
      const idle=[false,true],dim=[true,true];
      assert.deepEqual(states,{native:true,down:delayed?idle:dim,held:dim,moved:idle,cancelled:idle,released:idle},String(item));
    };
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
    if(width===390){
      // The same narrow viewport can be a handset or a desktop with a mouse.
      await loc("attach").hover();
      if(phone)await page.waitForTimeout(550);
      else await loc("rw-tip").waitFor();
      assert.equal(await visible("rw-tip"),!phone,"attachment hover hint");
      await page.mouse.move(1,1);
    }
    const manage=async()=>{
      const tap=async item=>phone?item.tap():item.click();
      const picker=async()=>{if(!await loc("session-list").isVisible())await click(phone?"phone-session":"picker-open")};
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
      if(phone&&width===390)await checkPress(page.locator("#appearance-icons button").nth(1),true);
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
      const more=page.locator(".host-more").nth(1);
      await more.waitFor();
      assert.match(await more.getAttribute("aria-label"),/更多操作/);
      if(phone)assert.ok((await more.boundingBox()).width>=44);
      const create=async()=>{
        if(!phone)await more.locator("..").hover();
        await tap(more);
        await tap(page.locator('#group-menu [data-command="session"]'));
      };
      await create();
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
      await picker();await create();
      await loc("appearance-name").fill("新会话");
      assert.equal(await loc("appearance-save").textContent(),"打开会话");
      await click("appearance-save");
      assert.equal(await page.evaluate(()=>requests.filter(r=>r.op==="create-session").length),1);
      await loc("question").fill("  新会话草稿\n第二行🙂");
      await loc("question").evaluate(input=>input.setSelectionRange(2,5));
      await picker();
      const items=page.locator(".session-item");
      if(phone){
        assert.ok(await items.last().evaluate(b=>b.matches('[aria-current="true"]')&&getComputedStyle(b).outlineStyle==="none"));
        assert.equal(await items.last().locator('use[href="#rw-check"]').count(),0);
        assert.equal(await items.last().locator(".session-symbol use").getAttribute("href"),"#session-icon-"+icon);
        assert.equal(await loc("phone-session").locator(".session-symbol").count(),0);
      }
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
      await checkHover(loc("edit-session"));
      if(width>=740){
        await checkHover(page.locator(".session-item:not([aria-current])").first());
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
    for(const key of ["phone-session","phone-host-open","phone-more","attach","voice","phone-model","phone-usage"]){
      await checkHover(loc(key));
      if(width===390)await checkPress(loc(key),false);
    }
    assert.ok(!await visible("picker-open"));
    assert.equal(await loc("phone-session").getAttribute("aria-label"),await loc("phone-name").textContent()+"，切换会话");
    const mark=loc("phone-caption").locator(":scope > .brand-icon");
    assert.equal(await mark.locator("use").getAttribute("href"),"#mark");
    assert.ok(await mark.evaluate(icon=>!icon.closest("button,a,[tabindex]")));
    assert.equal(await loc("phone-session").getAttribute("aria-haspopup"),"dialog");
    assert.equal(await loc("phone-session").getAttribute("aria-controls"),"phone-picker");
    const caption=await loc("caption").innerText();
    assert.doesNotMatch(caption,/处理中/);
    assert.ok(!await visible("presence"));
    assert.ok(await loc("caption").evaluate(bar=>{
      const box=s=>bar.querySelector(s).getBoundingClientRect(),mid=r=>r.top+r.height/2;
      const bounds=bar.getBoundingClientRect(),name=box("#phone-name"),agent=box("#phone-agent");
      const logo=box("#phone-caption>.brand-icon"),arrow=box(".session-chevron"),host=box("#phone-host-open"),more=box("#phone-more");
      return bounds.height===48&&box("#phone-session").height>=44&&host.height>=44&&name.width>agent.width&&agent.width>40&&
        [logo,name,agent,arrow,more].every(r=>Math.abs(mid(r)-mid(bounds))<=1)&&
        logo.width===24&&logo.right<=box("#phone-session").left&&name.right<=arrow.left&&arrow.right<=host.left&&host.right<=more.left;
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
    await checkHover(loc("models"));
    await click("models");
    if(width===390)await checkPress(loc("option-1"),true);
    await click("sheet-back");await click("cancel-options");
    assert.ok(!await visible("phone-sheet"));
    await click("phone-more");await checkHover(loc("phone-details"));
    await click("phone-details");await check("sheet");
    assert.equal(await loc("sheet-title").innerText(),"会话详情");
    assert.equal(await loc("sheet-back").getAttribute("aria-label"),"返回更多操作");
    await click("sheet-back");assert.ok(await visible("phone-actions")&&!await visible("sheet-back"));
    await click("phone-details");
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
    assert.deepEqual(await loc("phone-actions").locator("button,a").evaluateAll(rows=>rows.map(item=>item.id)),["phone-details","toggle-pause","phone-journal","menu-appearance","install"]);
    await click("install");
    assert.ok(await visible("install-help")&&!await visible("phone-sheet"));
    await loc("install-help").locator("button").tap();
    assert.ok(!await visible("install-help"));
    const field=loc("question");
    await field.fill("草稿");
    if(width===390)await checkPress(loc("send"),false);
    await mark.tap();
    assert.ok(await field.evaluate(el=>document.activeElement===el));
    assert.ok(!await visible("session-list")&&!await page.locator("dialog[open]").count());
    await loc("history").evaluate(node=>node.scrollTop=240);
    for(const [part,dismiss] of [["#phone-name","close"],[".session-chevron","escape"],["#phone-name","backdrop"]]){
      await loc("phone-session").locator(part).tap();
      await loc("phone-picker").evaluate(d=>Promise.all(d.getAnimations().map(a=>a.finished)));
      await check("picker");
      assert.ok(await visible("caption")&&await visible("history")&&!await visible("picker"));
      assert.equal(await loc("picker-title").innerText(),"切换会话");
      assert.ok(await loc("phone-picker").evaluate(d=>{
        const r=d.getBoundingClientRect();
        return d.matches(":modal")&&d.contains(document.getElementById("session-list"))&&
          r.top>=innerHeight*.2&&Math.abs(r.bottom-innerHeight)<1&&Math.abs(2*r.left+r.width-innerWidth)<1;
      }),"session switcher is a bottom sheet over the current chat");
      assert.equal(await loc("phone-session").getAttribute("aria-expanded"),"true");
      assert.ok(await page.locator(".session-item[aria-current]").evaluate(b=>
        !b.querySelector('use[href="#rw-check"]')&&getComputedStyle(b).outlineStyle==="none"&&
        getComputedStyle(b).backgroundColor!=="rgba(0, 0, 0, 0)"),
        "tapping the title highlights the current session without a checkmark or focus ring");
      if(dismiss==="close"){
        if(width===390){
          await page.waitForTimeout(550);
          assert.ok(!await visible("rw-tip"),"session focus opened a tooltip");
          assert.match(await page.locator(".session-item[aria-current]").getAttribute("aria-label"),/产品发布/);
          await checkPress(page.locator(".session-item:not([aria-current])").first(),true);
        }
        await checkHover(page.locator(".host-more").first());
        await checkHover(page.locator(".session-item:not([aria-current])").first());
        assert.ok(await loc("session-list").evaluate(list=>{
          const tinted=[...list.querySelectorAll(".session-item")].filter(b=>getComputedStyle(b).backgroundColor!=="rgba(0, 0, 0, 0)");
          return tinted.length===1&&tinted[0].hasAttribute("aria-current");
        }),"only the selected session is highlighted after a swipe");
      }
      if(dismiss==="escape")await page.keyboard.press("Escape");
      else if(dismiss==="backdrop")await page.touchscreen.tap(4,4);
      else await click("picker-close");
      assert.equal(await loc("phone-session").getAttribute("aria-expanded"),"false");
      assert.ok(await loc("phone-session").evaluate(b=>document.activeElement===b));
      assert.equal(await loc("history").evaluate(node=>node.scrollTop),240);
      assert.equal(await field.inputValue(),"草稿");
    }
    if(width===390){
      await loc("phone-session").press("Enter");
      assert.ok(await page.locator(".session-item[aria-current]").evaluate(b=>
        b.matches(":focus-visible")&&getComputedStyle(b).outlineStyle!=="none"),
        "opening by keyboard keeps the focus ring on the current session");
      await page.keyboard.press("Escape");
    }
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
    await page.evaluate(()=>{sample.group.ready=false;window.dispatchEvent(new Event("online"))});
    assert.equal(await loc("send-note").innerText(),"重新上线后可发送");
    assert.ok(await loc("send").isDisabled());
    await page.evaluate(()=>{sample.group.ready=true;sample.access="read";window.dispatchEvent(new Event("online"))});
    assert.equal(await loc("send-note").innerText(),"此设备仅可查看");
    assert.equal(await page.locator(".group-more").count(),0);
    await click("phone-more");
    assert.ok(!await visible("toggle-pause")&&await loc("send").isDisabled());
    await click("sheet-close");
    await click("phone-model");assert.ok(await loc("models").isDisabled()&&!await visible("save-options"));
    await click("sheet-close");await check("read only");
    console.log("PASS phone",engine,width,height);
  }finally{await ctx.close()}
}
// Test gesture cancellation independently of the browser's own scroll chaining.
async function checkSheetScroll(page){
  const get=s=>page.locator(s),history=get("#history"),list=get("#session-list");
  const state=target=>target.evaluate(el=>[getComputedStyle(el).overflowY,el.scrollTop]);
  const allowsPan=(target,dy,fingers=1)=>target.evaluate((node,[dy,fingers])=>{
    const send=(type,y)=>node.dispatchEvent(Object.assign(new Event(type,{bubbles:true,cancelable:true}),{
      touches:Array.from({length:fingers},()=>({clientX:100,clientY:y}))
    }));
    send("touchstart",120);
    return send("touchmove",120-dy);
  },[dy,fingers]);
  await history.locator(".bubble").first().waitFor();
  await history.evaluate(el=>el.scrollTop=240);
  await get("#phone-more").tap();
  assert.deepEqual(await state(history),["hidden",240]);
  assert.equal(await allowsPan(get("#phone-details"),50),false);
  assert.equal(await allowsPan(get("#sheet-title"),-50),false);
  assert.equal(await allowsPan(get("#phone-sheet"),50),false);
  assert.equal(await allowsPan(get("#phone-details"),50,2),true);
  await get("#sheet-close").tap();
  assert.deepEqual(await state(history),["auto",240]);
  await get("#phone-session").tap();
  const row=list.locator(".session-item").first();
  assert.equal(await allowsPan(row,50),false,"short picker consumes a swipe");
  await page.evaluate(()=>{
    for(let i=0;i<18;i++)sample.group.sessions.push({...sample.group.sessions[1],
      id:"node_"+String(i).padStart(56,"0"),name:"会话 "+(i+3),pinOrder:0});
    dispatchEvent(new Event("online"));
  });
  await list.locator(".session-item").nth(18).waitFor();
  await list.evaluate(el=>el.scrollTop=0);
  assert.equal(await allowsPan(row,-50),false);
  assert.equal(await allowsPan(row,50),true);
  await list.evaluate(el=>el.scrollTop=el.scrollHeight);
  assert.equal(await allowsPan(list,50),false);
  assert.equal(await allowsPan(list,-50),true);
  await list.evaluate(el=>el.scrollTop=200);
  await list.locator(".session-more").nth(6).tap();
  assert.deepEqual(await state(list),["hidden",200]);
  assert.equal(await allowsPan(get("#pin-action"),50),false);
  await get("#session-actions-close").tap();
  assert.deepEqual(await state(list),["auto",200]);
  assert.deepEqual(await state(history),["hidden",240]);
  await get("#picker-close").tap();
  assert.deepEqual(await state(history),["auto",240]);
}
// First visit, the same directory after a selection, and the next page load.
async function checkHome(browser,engine){
  const viewport={width:390,height:844},errors=[];
  const page=await browser.newPage({viewport,screen:viewport,isMobile:true,hasTouch:true,
    userAgent:"Mozilla/5.0 (iPhone) AppleWebKit/605.1.15 Mobile/15E148",serviceWorkers:"block"});
  page.setDefaultTimeout(4500);
  page.on("pageerror",e=>errors.push(e.message));
  const get=s=>page.locator(s),home=get("#phone-home"),rows=home.locator(".session-item");
  const refresh=changes=>page.evaluate(changes=>{
    Object.assign(sample,changes);dispatchEvent(new Event("online"));
  },changes);
  function directory(){
    sample.extra=true;
    sample.group.archivedSessions=[];
    Object.assign(sample.group.sessions[1],{pinOrder:1,pinBinding:"pin-v1",archiveBinding:"move-v1"});
    const normal=window.fetch;
    window.fetch=async(...args)=>{
      if(sample.fail)throw Error("offline");
      const res=await normal(...args);
      return sample.empty?{...res,json:async()=>({groups:[],view:null})}:res;
    };
  }
  try{
    await page.addInitScript("("+fixture.toString()+")();("+directory.toString()+")()");
    await page.route("**/*",r=>r.request().isNavigationRequest()?r.fulfill({contentType:"text/html",body:html,
      headers:{"Content-Security-Policy":process.env.REWIRE_CSP||""}}):r.abort());
    await page.goto("https://rewire.invalid/");
    await rows.first().waitFor();
    assert.equal(await get("#session-list").count(),1);
    assert.ok(!await get("#caption").isVisible()&&!await get(".compose").isVisible());
    assert.ok(await home.evaluate(h=>{
      const style=s=>getComputedStyle(document.querySelector(s));
      const paper=style("#caption").backgroundColor,ink=style("#phone-name").color;
      return getComputedStyle(h).backgroundColor===paper&&style("#home-directory").backgroundColor===paper&&
        style("#home-verse").color===ink&&style("#home-directory .session-item").color===ink&&
        style("#home-status").color===style("#phone-agent").color;
    }),"phone home and chat use the same light palette");
    assert.match(await get("#home-status").innerText(),/2 台主机在线.*3 个会话/);
    assert.equal(await home.locator(".agent-block").count(),2);
    assert.equal(await rows.first().locator(".pin-mark").count(),1);
    const more=home.locator(".session-more");
    assert.equal(await more.count(),1,"only ordinary writable sessions have row actions");
    await more.tap();
    assert.equal(await home.evaluate(el=>getComputedStyle(el).overflowY),"hidden");
    assert.equal(await get("#pin-action").innerText(),"取消置顶");
    await page.evaluate(()=>{sample.group.sessions[0].busy=true;dispatchEvent(new Event("online"))});
    assert.ok(await get("#session-actions").isVisible()&&await get("#archive-action").isEnabled());
    await page.evaluate(()=>{sample.group.sessions[1].waiting=2;dispatchEvent(new Event("online"))});
    assert.ok(await get("#archive-hint").isVisible()&&await get("#archive-action").isDisabled());
    assert.ok(await get("#pin-action").isEnabled());
    await page.evaluate(()=>{sample.group.sessions[1].pinBinding="pin-v2";dispatchEvent(new Event("online"))});
    assert.ok(!await get("#session-actions").isVisible());
    assert.equal(await home.evaluate(el=>getComputedStyle(el).overflowY),"auto");
    assert.equal(await page.evaluate(()=>requests.length),0);
    assert.equal(await get("#home-signals i").count(),2);
    assert.ok(await get("#home-orbit canvas").evaluate(c=>c.width>=c.clientWidth&&c.height>=c.clientHeight));
    assert.ok(await get("#home-signals i").first().evaluate(i=>i.getAnimations().length>0));
    const signal=await get("#home-signals i").first().elementHandle();
    await refresh({});
    assert.ok(await signal.evaluate(i=>i.isConnected),"regular poll reset the motion");
    await page.emulateMedia({reducedMotion:"reduce"});
    assert.equal(await home.evaluate(h=>h.querySelector("#home-signals").getAnimations({subtree:true}).length),0);
    await get("#install").tap();await get("#install-help button").tap();
    for(const size of [{width:320,height:568},{width:844,height:390},viewport]){
      await page.setViewportSize(size);
      await page.waitForFunction(()=>document.querySelector("#phone-home").clientHeight===innerHeight);
      assert.ok(await home.evaluate(h=>{
        const box=s=>h.querySelector(s).getBoundingClientRect();
        return h.scrollWidth<=h.clientWidth+1&&box(".session-item").bottom<=innerHeight&&
          box("#home-status").bottom<=innerHeight&&box("#home-verse").width<=innerWidth;
      }),engine+" home "+size.width);
    }
    await refresh({fail:true});
    assert.match(await get("#home-status").innerText(),/重新连接/);
    assert.equal(await get("#home-signals i").count(),0);
    await refresh({fail:false,empty:true});
    assert.equal(await rows.count(),0);
    assert.match(await home.innerText(),/等待主机上线/);
    await refresh({empty:false,access:"read"});
    assert.equal(await home.locator(".group-more").count(),0);
    assert.equal(await more.count(),0);
    await get("#archive-open").tap();
    assert.equal(await home.locator(".directory-note").textContent(),"暂无已归档的会话");
    await get("#archive-back").tap();
    await home.locator(".host-more").first().tap();
    assert.deepEqual(await get("#group-menu button:visible").allTextContents(),["查看主机状态"]);
    await get('#group-menu [data-command="host-status"]').tap();
    assert.match(await get("#host-note").innerText(),/权限/);
    await get("#host-close").tap();
    assert.ok(await home.isVisible());
    await refresh({access:"write"});
    await home.locator(".host-more").last().tap();
    await get('#group-menu [data-command="session"]').tap();
    await get("#appearance-name").fill("新会话");
    await get("#appearance-save").tap();
    await get("#phone-session").waitFor();
    assert.ok(!await home.isVisible());
    assert.equal(await get("#phone-name").textContent(),"新会话");
    assert.equal(await get("#phone-actions #install").count(),1);
    assert.equal(await get("#home-signals i").count(),0);
    await get("#phone-session").tap();
    await get("#phone-picker .session-item").first().tap();
    await page.reload();
    await get("#phone-picker .session-item[aria-current]").waitFor({state:"attached"});
    assert.ok(!await home.isVisible());
    assert.equal(await get("#phone-name").textContent(),"会话 02");
    await checkSheetScroll(page);
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,"phone home, motion, rotation, reconnect, read only, creation, reload and sheet scrolling");
  }finally{await page.close()}
}
module.exports={fixture,html};
if(require.main===module)(async()=>{
  for(const engine of process.argv.length>2?process.argv.slice(2):["chromium","webkit"]){
    const browser=await pw[engine].launch({headless:true});
    try{
      await checkHome(browser,engine);
      for(const [width,height,phone] of [[320,568,true],[390,844,true],[844,390,true],[430,932,true],[390,844,false],[740,535,false],[1280,768,false]]){
        try{await run(browser,engine,width,height,phone)}catch(e){console.error(engine,width,height);throw e}
      }
    }finally{await browser.close()}
  }
})().catch(e=>{console.error(e);process.exitCode=1});
