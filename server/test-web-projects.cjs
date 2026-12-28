// Invoked by test-projects.py with a real isolated agent and a disposable VM.
const assert=require("node:assert/strict"),pw=require("playwright-core"),path=require("node:path");
const [port,owner,chat,root,readyProject]=process.argv.slice(2),origin="http://127.0.0.1:"+port;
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
  const open=async()=>{
    await l('[data-owner="'+owner+'"]').click();
    await l('#group-menu [data-command="project"]').click();
    await l("#project-dialog").waitFor();
    assert.match(await l("#project-host").textContent(),/ProjectNode/);
  };
  const tree=l(".project-tree").filter({has:l("[data-project]").filter({hasText:name})});
  const editIcon=async()=>{
    await tree.locator(".project-add").click();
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
    await ready.locator(".project-add").click();
    await l('#group-menu [data-command="session"]').click();
    assert.match(await l("#appearance-agent").textContent(),/项目一$/);
    await l("#appearance-name").fill("方案 "+engine);
    await l("#appearance-save").click();
    await ready.locator("[data-session][aria-current]").filter({hasText:"方案 "+engine}).waitFor();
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
    await tree.locator(".project-add").click();
    assert.deepEqual(await l("#group-menu [data-command]:visible").evaluateAll(rows=>rows.map(r=>r.dataset.command)),["session","create-group","project-icon"]);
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
  }catch(e){
    console.error(errors,await l("#project-message").textContent(),calls.slice(-3).map(x=>x.op));
    await shot("project-fail");throw e;
  }finally{await ctx.close()}
}
(async()=>{
  for(const engine of ["chromium","webkit"]){
    const browser=await pw[engine].launch(engine==="chromium"?{ignoreDefaultArgs:["--hide-scrollbars"]}:{});
    try{await exercise(engine,browser)}finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack);process.exitCode=1});
