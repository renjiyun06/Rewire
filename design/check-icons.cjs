// Node.js + jsdom 26. Read only, including the optional check of a deployed page.
const fs = require("node:fs"), path = require("node:path"), assert = require("node:assert/strict");
const {JSDOM} = require("jsdom");
const read = file => fs.readFileSync(path.join(__dirname,"..",file),"utf8").replaceAll("\r\n","\n");
const data = JSON.parse(read("design/icons.json"));
const presets = new Map(Object.values(data.sessions).flat().map(([key,label,d])=>[key,{label,d}]));
const actions = new Map(Object.entries(data.actions).map(([key,d])=>
  [key,d.startsWith("@session:")?presets.get(d.slice(9)).d:d]));
const box = "0 0 "+data.style.viewBox+" "+data.style.viewBox;
const rust = read("design/generated/action-icons.rs"), presetRust = read("design/generated/session-icons.rs");
const attributes = {
  fill:"none",stroke:"currentColor","stroke-width":String(data.style.strokeWidth),
  "stroke-linejoin":data.style.linejoin,"stroke-linecap":data.style.linecap
};
for(const [key,value] of Object.entries(attributes)) assert.ok(rust.includes(key+'="'+value+'"'),key);
assert.ok(rust.includes("view: "+data.style.viewBox+"."));
for(const [key,d] of actions) assert.ok(rust.includes('symbol!('+key.replaceAll("-","_").toUpperCase()+', "'+d+'");'),key);
for(const [key,{d}] of presets) assert.ok(presetRust.includes('symbol!(SESSION_'+key.toUpperCase()+', "'+d+'");'),key);
assert.deepEqual(JSON.parse(read("design/session-icons.json")),data.sessions);
assert.ok(read("client/apps/windows/src/desktop.rs").includes('include!("../../../../design/generated/action-icons.rs")'));
assert.ok(read("client/apps/windows/src/desktop/session_editor.rs").includes('include!("../../../../../design/generated/session-icons.rs")'));
const src=path.join(__dirname,"../client/apps/windows/src");
for(const file of ["archive_ui.rs","caption.rs"]){
  assert.match(read("client/apps/windows/src/desktop/"+file),/&SETTINGS\b/,file+" settings icon");
}
for(const file of fs.readdirSync(src,{recursive:true}).filter(n=>n.endsWith(".rs")&&n.startsWith("desktop"))){
  const s=fs.readFileSync(path.join(src,file),"utf8");
  assert.doesNotMatch(s,/\bsymbol!\(|<path\s/,file);
}
function compare(svg,d,id){
  assert.ok(svg,id);
  assert.equal(svg.getAttribute("viewBox"),box,id);
  const p=svg.firstElementChild;
  assert.equal(svg.childElementCount,1,id);
  assert.equal(p.localName,"path",id);
  assert.equal(p.getAttribute("d"),d,id);
  for(const [name,value] of Object.entries(attributes))assert.equal(p.getAttribute(name),value,id);
}
function check(doc,name,chat){
  for(const [key,d] of actions)compare(doc.getElementById("rw-"+key),d,name+" "+key);
  if(chat){
    assert.deepEqual([...doc.querySelectorAll("symbol[data-icon]")].map(el=>el.dataset.icon),[...presets.keys()]);
    for(const [key,{d,label}] of presets){
      const svg=doc.getElementById("session-icon-"+key);
      compare(svg,d,key);assert.equal(svg.dataset.title,label);
    }
    // Media controls start disabled until the chat enables them.
    for(const [id,key] of [["attach","add"],["voice","mic"]]){
      const button=doc.getElementById(id);
      assert.ok(button?.matches("button:disabled"),name+" "+id);
      assert.equal(button.querySelector("use")?.getAttribute("href"),"#rw-"+key,name+" "+id);
    }
    const mark=fs.readFileSync(path.join(__dirname,"../client/assets/rewire.png"));
    assert.ok(doc.querySelector("#mark image")?.getAttribute("href")==="data:image/png;base64,"+mark.toString("base64"),name+" 42C");
    for(const region of ["#phone-caption >",".picker-head","#welcome"]){
      assert.equal(doc.querySelectorAll(region+' svg.brand-icon use[href="#mark"]').length,1,name+" "+region);
    }
  }
  const ids=[...doc.querySelectorAll("symbol")].map(s=>s.id);
  assert.equal(new Set(ids).size,ids.length,name+" duplicate symbol");
  for(const el of doc.querySelectorAll("use")){
    const id=el.getAttribute("href");
    assert.ok(id?.startsWith("#")&&doc.getElementById(id.slice(1)),name+" missing "+id);
  }
  for(const p of doc.querySelectorAll("svg path,svg rect,svg polyline,svg circle")){
    assert.ok(p.closest("symbol,.wordmark,.meter"),name+" inline icon "+p.outerHTML.slice(0,75));
  }
}
function preview(file){
  const dom=new JSDOM(read(file),{url:"file:///review.html",runScripts:"outside-only",pretendToBeVisual:true});
  const w=dom.window,d=w.document,errors=[];
  try{
    w.addEventListener("error",e=>errors.push(e.error));
    w.matchMedia=()=>({matches:false,addEventListener(){}});
    w.ResizeObserver=class{observe(){} disconnect(){}};
    w.HTMLElement.prototype.scrollIntoView=function(){};
    w.HTMLDialogElement.prototype.showModal=function(){this.open=true};
    w.HTMLDialogElement.prototype.close=function(){this.open=false};
    for(const script of d.scripts)w.eval(script.textContent);
    const click=id=>d.getElementById(id).click();
    check(d,file,false);
    click("toggle-rail");
    assert.equal(d.querySelector("#toggle-rail use").getAttribute("href"),"#rw-expand-sidebar");
    click("toggle-rail");click("max-win");
    assert.equal(d.querySelector("#max-win use").getAttribute("href"),"#rw-window-restore");
    click("max-win");
    if(file.includes("Activity")){
      for(const state of ["run","done","fail","remote"]){
        d.querySelector('[data-scene="'+state+'"]').click();check(d,file,false);
      }
    }else{
      click("profile");click("show-model");
      assert.ok(d.querySelector('#pick-list [aria-pressed=true] use[href="#rw-check"]'));
    }
    if(errors.length)throw errors[0];
    check(d,file,false);
  }finally{w.close()}
}
async function main(){
  const source=read("server/src/Rewire-Home/RwHomePage.class.st");
  const method=name=>source.split("RwHomePage class >> "+name+" [\n    ^ '")[1].split("'\n]\n\n{ #category")[0].replaceAll("''","'");
  check(new JSDOM(method("icons")+method("chatLayout")).window.document,"chat",true);
  check(new JSDOM(read("design/index.html")).window.document,"design",false);
  for(const file of ["Rewire-Design-Preview.html","Rewire-Activity-Preview.html"])preview(file);
  const version=read("client/VERSION").trim();
  const release=new JSDOM(read("releases/"+version+"/index.html")).window.document;
  compare(release.querySelector(".get a svg"),actions.get("download"),"release");
  if(process.argv[2]){
    const res=await fetch(process.argv[2],{signal:AbortSignal.timeout(10000)});
    assert.equal(res.status,200);
    check(new JSDOM(await res.text()).window.document,"deployed",true);
  }
  console.log("PASS",actions.size,"actions,",presets.size,"presets, Windows, web, previews and release",version,process.argv[2]?"including live HTML":"");
}
main().catch(e=>{console.error(e);process.exitCode=1});
