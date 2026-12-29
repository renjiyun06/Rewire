// Invoked by test-projects.py with a real isolated agent and a disposable VM.
const assert=require("node:assert/strict"),pw=require("playwright-core"),path=require("node:path");
const [port,owner,chat,root,readyProject]=process.argv.slice(2),origin="http://127.0.0.1:"+port;
async function previewLayout(page){
  const layout=await page.locator("#file-viewer").evaluate(dialog=>{
    const get=s=>document.querySelector(s),box=s=>get(s).getBoundingClientRect();
    const phone=document.documentElement.classList.contains("handset");
    const head=box(".file-head"),body=box("#file-body"),title=box("#file-name");
    const bottom=dialog.getBoundingClientRect().bottom-parseFloat(getComputedStyle(dialog).paddingBottom);
    return {
      height:head.height,session:parseFloat(getComputedStyle(get(phone?"#caption":".room-head")).height),
      contentFills:Math.abs(body.top-head.bottom)<1&&Math.abs(body.bottom-bottom)<1,
      titleFits:title.width>0&&title.top>=head.top&&title.bottom<=head.bottom&&
        title.left>=box(phone?"#file-back":"#picker-open").right&&title.right<=box("#file-refresh").left,
      footer:!!dialog.querySelector(".file-foot,#file-info,#file-copy")
    };
  });
  assert.equal(layout.height,layout.session);
  assert.ok(layout.contentFills&&layout.titleFits&&!layout.footer,JSON.stringify(layout));
}
async function exercise(engine,browser){
  const ctx=await browser.newContext({viewport:{width:1080,height:720},serviceWorkers:"block"});
  ctx.setDefaultTimeout(8500);
  await ctx.route("**/*",r=>new URL(r.request().url()).origin===origin?r.continue():r.abort());
  const p=await ctx.newPage(),errors=[],calls=[];
  p.on("pageerror",e=>errors.push(e.message));
  p.on("request",r=>{
    if(r.url().endsWith("/node/sessions")&&r.method()==="POST")calls.push(r.postDataJSON());
  });
  const l=s=>p.locator(s),name=engine==="webkit"?"前端原型":"设计资料";
  const shot=async id=>{
    if(process.env.REWIRE_PROJECT_PROOF)await p.screenshot({path:path.join(process.env.REWIRE_PROJECT_PROOF,engine+"-"+id+".png")});
  };
  const hostMore=l('[data-owner="'+owner+'"]');
  const showActions=async button=>{
    await button.locator("..").hover();
    await button.click();
  };
  const visibility=button=>button.evaluate(b=>[getComputedStyle(b).opacity,getComputedStyle(b).pointerEvents]);
  const open=async()=>{
    await showActions(hostMore);
    assert.deepEqual(await l("#group-menu [data-command]:visible").allTextContents(),["新建会话","新建分组","新建项目","查看主机状态"]);
    await shot("host-actions");
    await l('#group-menu [data-command="project"]').click();
    await l("#project-dialog").waitFor();
    assert.match(await l("#project-host").textContent(),/ProjectNode/);
  };
  const tree=l(".project-tree").filter({has:l("[data-project]").filter({hasText:name})});
  const editIcon=async()=>{
    await showActions(tree.locator(".project-head > .group-more"));
    await l('#group-menu [data-command="project-icon"]').click();
    await l("#project-dialog").waitFor();
    assert.equal(await l("#project-current").textContent(),name);
    assert.equal(await l("#project-directory").isVisible(),false);
    assert.equal(await l("#project-save").isDisabled(),true);
  };
  const upload=async()=>{
    await l("#project-file").setInputFiles(path.join(__dirname,"../client/assets/rewire.png"));
    await l('#project-photo[aria-pressed=true] canvas').waitFor();
    assert.deepEqual(await l("#project-preview canvas").evaluate(c=>[c.width,c.height]),[36,36]);
  };
  const positions=row=>row.evaluate(node=>{
    const rect=selector=>node.querySelector(selector).getBoundingClientRect();
    const icon=rect(".session-symbol");
    return [icon.left,icon.width,rect(".pick-name").left,node.getBoundingClientRect().height];
  });
  const aligned=async()=>{
    const base=await positions(l('[data-session="'+owner+'"]'));
    assert.deepEqual(await positions(l(".group-toggle").filter({hasText:"会话分组"})),base);
    assert.deepEqual(await positions(tree.locator("[data-project]")),base);
    const child=await positions(l(".group-toggle").filter({hasText:"嵌套分组"}));
    assert(child[0]>base[0]);
    assert.deepEqual(await positions(tree.locator("[data-files]")),child);
    const subdir=await positions(tree.locator("[data-branch]").filter({hasText:"src"}));
    assert(subdir[0]>child[0]);
    for(const text of ["notes.md","external"]){
      assert.deepEqual(await positions(tree.locator(".project-leaf").filter({hasText:text})),subdir);
    }
  };
  const glyph=async(text,id)=>{
    const use=tree.locator(".project-leaf").filter({hasText:text}).locator("use");
    assert.equal(await use.getAttribute("href"),"#"+id,text);
    assert.ok(await use.evaluate(el=>{
      const {width,height}=el.getBBox();
      return width>0&&height>0&&el.ownerSVGElement.getAttribute("aria-hidden")==="true";
    }),text);
  };
  try{
    await p.goto(origin);
    await l('[data-session="'+chat+'"]').click();
    await l("#question:enabled").fill("草稿保留");
    const ready=l('.project-tree:has([data-project="'+readyProject+'"])');
    const dots=button=>button.evaluate(b=>{
      const s=getComputedStyle(b,"::before"),box=b.getBoundingClientRect();
      return [box.x+box.width/2,s.width,s.height,s.boxShadow];
    });
    const hostDots=await dots(hostMore);
    assert.deepEqual(hostDots.slice(1,3),["3px","3px"]);
    assert.notEqual(hostDots[3],"none");
    assert.deepEqual(await dots(ready.locator(".project-head > .group-more")),hostDots);
    assert.equal(await l('#session-list use[href="#rw-add"],#session-list use[href="#rw-pulse"]').count(),0);
    const projectMore=ready.locator(".project-head > .group-more");
    await p.mouse.move(600,240);
    assert.deepEqual(await visibility(projectMore),["0","none"]);
    await ready.locator("[data-project]").hover();
    assert.deepEqual(await visibility(projectMore),["1","auto"]);
    assert.deepEqual(await visibility(hostMore),["0","none"]);
    await p.mouse.move(600,240);
    assert.deepEqual(await visibility(projectMore),["0","none"]);
    await showActions(projectMore);
    await p.mouse.move(600,240);
    assert.deepEqual(await visibility(projectMore),["1","auto"],"open menu keeps its trigger visible");
    await l('#group-menu [data-command="session"]').click();
    assert.match(await l("#appearance-agent").textContent(),/项目一$/);
    await l("#appearance-name").fill("方案 "+engine);
    await l("#appearance-save").click();
    await ready.locator("[data-session][aria-current]").filter({hasText:"方案 "+engine}).waitFor();
    await ready.locator("[data-project]").click();
    await p.mouse.move(600,240);
    assert.deepEqual(await visibility(projectMore),["1","auto"],"collapsed project represents selected session");
    await ready.locator("[data-project]").click();
    await l('[data-session="'+chat+'"]').click();
    await l("#question:enabled").waitFor();
    assert.equal(await l("#question").inputValue(),"草稿保留");
    assert.equal(calls.filter(x=>x.op==="project-list").length,0);
    await ready.locator("[data-project]").click();
    console.log("PASS",engine,"create directly in an existing project, keeping other drafts and files untouched");
    await open();
    await l("#project-name").fill(name);
    await l("#project-choices button").first().waitFor();
    await l("#project-more").click();
    if(engine==="chromium"){
      for(const id of ["project-body","project-choices"]){
        const theme=await l("#"+id).evaluate(el=>{
          const css=pseudo=>getComputedStyle(el,"::-webkit-scrollbar"+pseudo);
          return [css("").width,css("-thumb").backgroundColor,css("-button").display];
        });
        assert.equal(theme[0],"8px");
        assert.notEqual(theme[1],"rgba(0, 0, 0, 0)");
        assert.equal(theme[2],"none");
      }
    }
    for(const height of [720,480]){
      await p.setViewportSize({width:1080,height});
      const scroll=await l("#project-body").evaluate(body=>{
        const box=id=>document.querySelector(id).getBoundingClientRect();
        const dialog=body.closest("dialog"),initial=[box("#project-title").top,box("#project-save").bottom];
        body.scrollTop=body.scrollHeight;
        const final=[box("#project-title").top,box("#project-save").bottom];
        const scrolled=body.scrollTop;
        body.scrollTop=0;
        return {initial,final,scrolled,outer:dialog.scrollHeight-dialog.clientHeight,
          overflow:body.scrollWidth-body.clientWidth,contained:getComputedStyle(body).overscrollBehaviorY};
      });
      assert.deepEqual(scroll.initial,scroll.final);
      assert(scroll.scrolled>0&&scroll.outer<=1&&scroll.overflow<=1,JSON.stringify(scroll));
      assert(scroll.final[0]>=0&&scroll.final[1]<=height);
      assert.equal(scroll.contained,"contain");
      await shot("project-scroll-"+height);
      if(process.env.REWIRE_PROJECT_PROOF&&height===720){
        await l("#project-dialog").screenshot({path:path.join(process.env.REWIRE_PROJECT_PROOF,engine+"-more-icons.png")});
      }
    }
    await p.setViewportSize({width:1080,height:720});
    await l("#project-more").click();
    await l('#project-icons label:has(input[value="book"])').click();
    await l("#project-choices button").first().click();
    await l("#project-choices button").filter({hasText:"demo"}).click();
    await l("#project-choices button").filter({hasText:"src"}).waitFor();
    assert.equal(await l("#project-path").inputValue(),root+"/demo");
    await l("#project-up").click();
    await l("#project-choices button").filter({hasText:"demo"}).waitFor();
    await l("#project-path").fill(root+"/demo");
    await l("#project-path").press("Enter");
    await l("#project-choices button").filter({hasText:"src"}).waitFor();
    await upload();
    await shot("project-dialog");
    await l("#project-save").click();
    await l("#project-dialog").waitFor({state:"hidden"});
    await tree.locator(".project-leaf").filter({hasText:"notes.md"}).waitFor();
    assert.equal(await tree.locator(".project-leaf button").count(),0);
    assert.equal(await tree.locator(".project-leaf").filter({hasText:"入口.rs"}).count(),0);
    const src=tree.locator("button[data-branch]").filter({hasText:"src"});
    await src.click();
    await tree.locator(".project-leaf").filter({hasText:"入口.rs"}).waitFor();
    assert.equal(calls.filter(x=>x.op==="project-list").length,2);
    assert.deepEqual(calls.filter(x=>x.op==="project-list").at(-1).parts,["src"]);
    assert.equal(await l("#question").inputValue(),"草稿保留");
    const sent=calls.find(x=>x.op==="project-create");
    assert.match(sent.icon,/^rgba36:[A-Za-z0-9+/]{6912}$/);
    assert(!JSON.stringify(sent).includes("rewire.png"));
    await tree.locator("[data-project] canvas.session-symbol").waitFor();
    const view=text=>tree.locator("button.project-leaf").filter({hasText:text}).click();
    const fileReads=()=>calls.filter(x=>x.op==="project-read");
    assert.equal(fileReads().length,0);
    assert.equal(await tree.locator("button.project-leaf").filter({hasText:"external"}).count(),0);
    await view("notes.md");
    await l("#file-body .file-markdown h1").filter({hasText:"项目说明"}).waitFor();
    assert.equal(await l("#file-body table").count(),1);
    assert.equal(await l("#file-body script").count(),0);
    await l("#file-body .hljs-keyword").first().waitFor();
    await previewLayout(p);
    await shot("project-markdown");
    await p.mouse.move(600,240);
    const visibleMenus=()=>l("#session-list :is(.host-more,.group-more,.session-more)").evaluateAll(buttons=>
      buttons.filter(b=>b.getClientRects().length&&getComputedStyle(b).opacity==="1").map(b=>b.className));
    assert.deepEqual(await visibleMenus(),[],"file preview suppresses the background session's menu");
    await tree.locator("[data-project]").click();
    await p.mouse.move(600,240);
    assert.deepEqual(await visibleMenus(),["group-more"],"collapsed project represents selected file");
    await tree.locator("[data-project]").click();
    await showActions(hostMore);
    await l("#group-menu").waitFor();
    await p.keyboard.press("Escape");
    assert.ok(!await l("#group-menu").isVisible()&&await l("#file-viewer").isVisible());
    await l("#picker-open").click();
    await previewLayout(p);
    await l("#picker-open").click();
    await l("#file-raw").click();
    assert.match(await l("#file-body .file-source code").textContent(),/^# 项目说明/);
    assert.equal(await l("#file-body .file-lines").textContent().then(s=>s.split("\n")[0]),"1");
    await l("#file-rendered").click();
    assert.equal(fileReads().length,1);
    await view("client.TS");
    const code=l(".file-source code").filter({hasText:"function greet"});
    await code.waitFor();
    await previewLayout(p);
    assert.equal(await l("#file-location").textContent(),name+" / src");
    assert.equal(await l("#file-body .file-lines").textContent(),"1\n2\n3\n4\n5");
    await l("#file-body .hljs-keyword").first().waitFor();
    await shot("project-code");
    await l("#file-refresh").click();
    await code.waitFor();
    assert.equal(fileReads().length,3);
    await view("示例.st");
    await l(".file-source .hljs-string").filter({hasText:"你好，"}).waitFor();
    await view("page.html");
    await l(".file-source code").filter({hasText:"window.injected"}).waitFor();
    assert.equal(await l("#file-body script").count(),0);
    assert.equal(await p.evaluate(()=>window.injected),undefined);
    await view("入口.rs");
    await l("#file-body").filter({hasText:"空文件"}).waitFor();
    await p.keyboard.press("Escape");
    await l("#file-viewer").waitFor({state:"hidden"});
    assert.equal(await l("#question:enabled").inputValue(),"草稿保留");
    assert.equal(await l("#file-body").textContent(),"");
    // Switch twice before either read completes, then return via the active session.
    await tree.evaluate(t=>{
      const open=name=>[...t.querySelectorAll("button.project-leaf")].find(b=>b.textContent===name).click();
      open("notes.md");open("client.TS");
    });
    await code.waitFor();
    assert.equal(await l("#file-name").textContent(),"client.TS");
    await l('[data-session="'+chat+'"]').click();
    await l("#file-viewer").waitFor({state:"hidden"});
    assert.equal(await l("#question").inputValue(),"草稿保留");
    console.log("PASS",engine,"on-demand Markdown, TypeScript, Smalltalk, HTML as text, empty file, Escape and draft");
    const directoryCalls=()=>calls.filter(x=>["project-create","project-pick","project-list"].includes(x.op)).length;
    const readsBefore=directoryCalls();
    await editIcon();
    assert.equal(await l("#project-icon-groups button").count(),5);
    assert.equal(await l("#project-grid label").count(),24);
    await l("#project-icon-groups button").filter({hasText:"技术"}).click();
    await l('#project-grid label:has([value="rocket"])').click();
    await l("#project-cancel").click();
    assert.equal(await tree.locator("[data-project] canvas").count(),1);
    assert.equal(calls.filter(x=>x.op==="project-icon").length,0);
    await editIcon();
    await l('#project-grid label:has([value="book"])').click();
    await l("#project-save").click();
    await l("#project-dialog").waitFor({state:"hidden"});
    assert.equal(await tree.locator("[data-project] .session-symbol use").getAttribute("href"),"#session-icon-book");
    await editIcon();
    await l("#project-file").setInputFiles({name:"invalid.png",mimeType:"image/png",buffer:Buffer.from("invalid")});
    await l("#project-message").filter({hasText:/请选择 PNG/}).waitFor();
    assert(await l("#project-save").isDisabled());
    await upload();
    await shot("project-photo");
    await l("#project-save").click();
    await l("#project-dialog").waitFor({state:"hidden"});
    await tree.locator("[data-project] canvas.session-symbol").waitFor();
    assert.deepEqual(calls.filter(x=>x.op==="project-icon").map(x=>x.iconVersion),[0,1]);
    assert.equal(directoryCalls(),readsBefore);
    assert.equal(await l("#question").inputValue(),"草稿保留");
    console.log("PASS",engine,"create with photo, cancel, preset, invalid image, replace, no extra reads");
    await glyph("external","session-icon-link");
    await glyph("未知.weirdext","rw-file");
    for(const [file,icon] of Object.entries({
      "入口.rs":"rust","notes.md":"markdown","guide.md":"markdown","app.js":"javascript",
      "client.TS":"typescript","Main.java":"java","item.d.ts":"typescript-def","App.tsx":"react_ts",
      "view.jsx":"react","build.py":"python","style.css":"css","page.html":"html","main.go":"go",
      "Dockerfile":"docker",".gitignore":"git","package.json":"nodejs","tsconfig.json":"tsconfig","data.json":"json"
    }))await glyph(file,"file-icon-"+icon);
    assert.equal(await tree.locator(".project-leaf :is(button,a)").count(),0);
    console.log("PASS",engine,"project file icons, exact names, mixed case, compound extensions and fallback");
    for(const key of ["Home","End","Enter"]){
      await l("#rail-width").press(key);
      await aligned();
    }
    await shot("project-tree");
    await src.click();
    assert.equal(await tree.locator(".project-leaf").filter({hasText:"入口.rs"}).count(),0);
    await tree.locator("[data-branch]").filter({hasText:"docs"}).click();
    for(const [text,icon] of [["说明.PDF","pdf"],["表格.xlsx","table"],["演示.pptx","powerpoint"],
      ["照片.png","image"],["归档.tar.gz","zip"],["音乐.mp3","audio"],["视频.mp4","video"],["LICENSE","license"]]){
      await glyph(text,"file-icon-"+icon);
    }
    await view("照片.png");
    await l("#file-body .file-image img").waitFor();
    await l("#file-body img").evaluate(img=>img.decode());
    await view("说明.PDF");
    await l("#file-body .file-message").filter({hasText:"暂不支持"}).waitFor();
    await l("#file-close").click();
    await shot("project-icons");
    await tree.locator(".project-refresh").first().click();
    await tree.locator(".project-leaf").filter({hasText:"notes.md"}).waitFor();
    await aligned();
    await open();
    await l("#project-name").fill("无效路径");
    await l("#project-path:enabled").fill(root+"/demo/notes.md");
    await l("#project-save").click();
    await l("#project-message").filter({hasText:/不存在|允许范围/}).waitFor();
    await l("#project-cancel").click();
    const project=tree.locator("[data-project]"),files=tree.locator("[data-files]");
    const member=l('[data-session="'+owner+'"]'),host=l('.agent-block[data-machine="'+owner+'"] .node-label');
    const branch=l(".group-toggle").filter({hasText:"会话分组"});
    const reads=calls.filter(x=>x.op==="project-list").length;
    await files.click();
    await showActions(tree.locator(".project-head > .group-more"));
    assert.deepEqual(await l("#group-menu [data-command]:visible").evaluateAll(rows=>rows.map(r=>r.dataset.command)),["session","create-group","project-icon"]);
    await shot("project-actions");
    await l('#group-menu [data-command="create-group"]').click();
    await l("#group-name").fill("项目需求");await l("#group-save").click();
    await tree.locator(".group-toggle").filter({hasText:"项目需求"}).waitFor();
    assert.equal(await project.getAttribute("draggable"),null);
    await project.click();
    await files.waitFor({state:"hidden"});
    await member.dragTo(project,{targetPosition:{x:37,y:3}});
    await tree.locator('[data-session="'+owner+'"]').waitFor();
    assert.equal(await member.count(),1);
    await branch.dragTo(project);
    await tree.locator(".group-toggle").filter({hasText:"嵌套分组"}).waitFor();
    assert.equal(await branch.count(),1);
    assert.equal(await tree.locator(".group-children > :last-child > [data-files]").count(),1);
    assert.equal(await l("#question").inputValue(),"草稿保留");
    await shot("project-sessions");
    await branch.dragTo(host);
    await tree.locator(".group-toggle").filter({hasText:"嵌套分组"}).waitFor({state:"detached"});
    await member.dragTo(host);
    await tree.locator('[data-session="'+owner+'"]').waitFor({state:"detached"});
    assert.equal(await member.count(),1);
    assert.equal(calls.filter(x=>x.op==="project-list").length,reads);
    console.log("PASS",engine,"project menu, collapsed drops, nested group moves, draft retention, independent files");
    await l(".project-tree").filter({has:l("[data-project]").filter({hasText:"大目录"})}).locator("[data-files]").click();
    await l(".project-more").click();
    await l(".project-leaf").filter({hasText:/^77$/}).waitFor();
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,"create with picker/path, per-level display, collapse, refresh, denial, paging and drafts");
    await phoneProjects(engine,browser,p);
  }catch(e){
    console.error(errors,await l("#project-message").textContent(),calls.slice(-3).map(x=>x.op));
    await shot("project-fail");throw e;
  }finally{await ctx.close()}
}
async function phoneProjects(engine,browser,desktop){
  const phone=await browser.newPage({...pw.devices[engine==="webkit"?"iPhone 13":"Pixel 7"],serviceWorkers:"block"});
  const m=s=>phone.locator(s),tap=s=>m(s).tap();
  const name="手机项目 "+engine,groupName="手机分组 "+engine,errors=[];
  const tree=p=>p.locator(".project-tree").filter({has:p.locator("[data-project]").filter({hasText:name})});
  const branch=tree(phone),host=m('.agent-block[data-machine="'+owner+'"]');
  const main='[data-session="'+owner+'"]',more='[data-actions="'+owner+'"]';
  const command=op=>tap('#session-actions [data-command="'+op+'"]');
  const projectOp=async op=>{await branch.locator(".project-head > .group-more").tap();await command(op)};
  const destination=async text=>{
    await m("#group-destinations label").filter({hasText:text}).tap();
    await tap("#group-save");await m("#group-dialog").waitFor({state:"hidden"});
  };
  const shot=async id=>{
    if(process.env.REWIRE_PROJECT_PROOF)await phone.screenshot({scale:"css",path:path.join(process.env.REWIRE_PROJECT_PROOF,engine+"-phone-"+id+".png")});
  };
  phone.setDefaultTimeout(7500);
  phone.on("pageerror",e=>errors.push(e.message));
  try{
    await phone.goto(origin);
    await tap('[data-owner="'+owner+'"]');
    assert.deepEqual(await m("#group-menu [data-command]:visible").allTextContents(),["新建会话","新建分组","新建项目","查看主机状态"]);
    await shot("host-actions");await command("project");
    await m("#project-name").fill(name);
    await tap("#project-more");
    await m("#project-icon-groups button").filter({hasText:"技术"}).tap();
    await tap('#project-grid label:has([value="rocket"])');
    await tap("#project-more");
    await m("#project-choices button").first().tap();
    await m("#project-choices button").filter({hasText:"demo"}).tap();
    await m("#project-choices button").filter({hasText:"src"}).waitFor();
    assert.equal(await m("#project-path").inputValue(),root+"/demo");
    await shot("project-create");
    await tap("#project-save");
    await branch.locator(".project-leaf").filter({hasText:"notes.md"}).waitFor();
    assert.equal(await branch.locator("[data-project]").textContent(),name,"empty phone projects have no count");
    assert.equal(await branch.locator("[data-project] .session-symbol use").getAttribute("href"),"#session-icon-rocket");
    await branch.locator("[data-branch]").filter({hasText:"src"}).tap();
    const leaf=branch.locator(".project-leaf").filter({hasText:"package.json"});
    await leaf.waitFor();
    assert.equal(await leaf.locator("use").getAttribute("href"),"#file-icon-nodejs");
    assert.equal(await branch.locator(".project-leaf :is(button,a)").count(),0);
    await branch.locator("button.project-leaf").filter({hasText:"notes.md"}).tap();
    await m("#file-body .file-markdown h1").filter({hasText:"项目说明"}).waitFor();
    assert.equal(await m("#file-viewer").evaluate(d=>d.matches(":modal")),true);
    await previewLayout(phone);
    await shot("project-markdown");
    await tap("#file-raw");
    await m(".file-source code").waitFor();
    await shot("project-source");
    await tap("#file-back");
    await leaf.waitFor();
    await branch.locator("button.project-leaf").filter({hasText:"client.TS"}).tap();
    await m(".file-source code").filter({hasText:"function greet"}).waitFor();
    await previewLayout(phone);
    await shot("project-code");
    await tap("#file-back");
    await leaf.waitFor();
    console.log("PASS",engine,"phone Markdown and code previews, return to expanded tree");
    await branch.locator(".project-refresh").first().tap();
    await leaf.waitFor({state:"detached"});
    await branch.locator(".project-leaf").filter({hasText:"notes.md"}).waitFor();
    await projectOp("project-icon");
    await m("#project-file").setInputFiles(path.join(__dirname,"../client/assets/rewire.png"));
    await m("#project-photo[aria-pressed=true] canvas").waitFor();
    for(const viewport of [{width:320,height:568},{width:740,height:320},{width:390,height:810}]){
      await phone.setViewportSize(viewport);
      await phone.waitForFunction(()=>{
        const d=document.querySelector("#project-dialog"),save=document.querySelector("#project-save");
        return save.getBoundingClientRect().bottom<=innerHeight&&d.scrollWidth<=d.clientWidth+1&&
          d.querySelector("#project-body").clientHeight>60&&d.getBoundingClientRect().top>=0;
      });
    }
    await shot("project-icon");
    await tap("#project-save");
    await branch.locator("[data-project] canvas").waitFor();
    await projectOp("create-group");await m("#group-name").fill(groupName);await tap("#group-save");
    const head=m(".group-head").filter({hasText:groupName});
    await head.waitFor();
    await tap(more);await tap("#group-session");await destination(groupName);
    await branch.locator(main).waitFor();
    assert.equal(await branch.locator("[data-project]").textContent(),name,"phone project omits the nested total");
    assert.equal(await head.locator(".group-toggle").textContent(),groupName);
    assert.equal(await head.locator(".group-toggle").getAttribute("data-tip"),groupName);
    await branch.locator("[data-project]").scrollIntoViewIfNeeded();
    await shot("project-tree");
    await desktop.evaluate(()=>dispatchEvent(new Event("online")));
    await tree(desktop).locator("[data-project] canvas").waitFor();
    await tree(desktop).locator(main).waitFor();
    await head.locator(".group-more").tap();await command("move-group");await destination("主机下");
    await branch.locator(main).waitFor({state:"detached"});
    await host.locator(".session-group:not(.project-tree)").filter({hasText:groupName}).locator(main).waitFor();
    await tap(more);await tap("#group-session");await destination(name);
    await branch.locator(main).waitFor();
    await tap(more);await tap("#group-session");await destination("主机下");
    await host.locator(":scope > .session-row "+main).waitFor();
    await branch.locator("[data-project]").tap();
    const many=host.locator(".project-tree").filter({has:m("[data-project]").filter({hasText:"大目录"})});
    await many.locator("[data-files]").tap();
    await many.locator(".project-more").tap();
    await many.locator(".project-leaf").filter({hasText:/^77$/}).waitFor();
    const ready=m('.project-tree:has([data-project="'+readyProject+'"])');
    const projectMore=ready.locator(".project-head > .group-more");
    assert.equal(await projectMore.evaluate(b=>getComputedStyle(b).opacity),"1");
    await projectMore.tap();await command("session");
    const fresh="项目内会话 "+engine;
    await m("#appearance-name").fill(fresh);await tap("#appearance-save");
    await m("#phone-name").filter({hasText:fresh}).waitFor();await tap("#phone-session");
    await ready.locator('[data-session][aria-current]').filter({hasText:fresh}).waitFor();
    assert.equal(await ready.locator("[data-project]").textContent(),"项目一");
    assert.ok(await ready.locator(".project-head > .group-more").isVisible());
    assert.deepEqual(errors,[]);
    console.log("PASS",engine,"touch project creation, upload, directory reads, paging, nested moves, desktop sync and project conversation");
  }catch(e){
    await shot("project-failure");console.error(errors,await m("#project-message").textContent());throw e;
  }finally{await phone.close()}
}
(async()=>{
  for(const engine of ["chromium","webkit"]){
    const browser=await pw[engine].launch(engine==="chromium"?{ignoreDefaultArgs:["--hide-scrollbars"]}:{});
    try{await exercise(engine,browser)}finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack);process.exitCode=1});
