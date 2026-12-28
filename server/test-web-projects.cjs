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
    assert.equal(await tree.locator("[data-project] .session-symbol use").getAttribute("href"),"#session-icon-book");
    await glyph("入口.rs","rw-code");await glyph("external","session-icon-link");
    for(const key of ["Home","End","Enter"]){
      await l("#rail-width").press(key);
      await aligned();
    }
    await shot("project-tree");
    await src.click();
    assert.equal(await tree.locator(".project-leaf").filter({hasText:"入口.rs"}).count(),0);
    await tree.locator("[data-branch]").filter({hasText:"docs"}).click();
    for(const [text,icon] of [["说明.PDF","pdf"],["表格.xlsx","sheet"],["演示.pptx","slides"],
      ["照片.png","image"],["归档.tar.gz","archive"],["音乐.mp3","sound"],["视频.mp4","movie"],["LICENSE","file"]]){
      await glyph(text,"rw-"+icon);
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
    assert.deepEqual(await l("#group-menu [data-command]:visible").evaluateAll(rows=>rows.map(r=>r.dataset.command)),["session","create-group"]);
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
    console.error(errors,await l("#project-message").textContent(),calls.slice(-3));
    await shot("project-fail");throw e;
  }finally{await ctx.close()}
}
(async()=>{
  for(const engine of ["chromium","webkit"]){
    const browser=await pw[engine].launch();
    try{await exercise(engine,browser)}finally{await browser.close()}
  }
})().catch(e=>{console.error(e.stack);process.exitCode=1});
