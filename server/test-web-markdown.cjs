// Run with Node.js and jsdom 26. Exercise the exact script embedded in the Pharo method.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const {JSDOM} = require("jsdom");
const source = fs.readFileSync(path.join(__dirname,"src/Rewire-Home/RwHomePage.class.st"),"utf8").replaceAll("\r\n","\n");
const script = source.split("RwHomePage class >> chatScript [\n    ^ '")[1].split("'\n]\n\n{ #category")[0].replaceAll("''","'");
new Function(script); // Validate that embedding did not corrupt the rest of the chat script.
const start = script.indexOf("// The bundled lexer");
const end = script.indexOf("function render(turns,force)",start);
assert(start>=0 && end>start && !/<\/script/i.test(script));
const layout = source.split("RwHomePage class >> chatLayout [\n    ^ '")[1].split("'\n]\n\n{ #category")[0].replaceAll("''","'");
const {window} = new JSDOM(layout,{runScripts:"outside-only"});
const icons = script.slice(script.indexOf("function svgIcon("),script.indexOf("function editable()"));
const bubble = window.eval("(()=>{"+icons+script.slice(start,end)+";return bubble;})()");
const sample = "# 周末散步计划\n\n**周六早上 8 点**，在老桥旁的面包店集合。\n\n## 随身清单\n\n- [ ] 水壶\n- [ ] 遮阳帽\n- [x] 一本用来夹落叶的笔记本\n\n> 如果下雨，就留在面包店，挑个靠窗的位置看雨。";
const reply = text=>bubble("Rewire",text,"",1798105124);
const el = reply(sample);
assert.equal(el.querySelector("h1")?.textContent,"周末散步计划");
assert.equal(el.querySelector("h2").textContent,"随身清单");
assert.equal(el.querySelector("strong").textContent,"周六早上 8 点");
const tasks = [...el.querySelectorAll("li.task input:disabled")];
assert.deepEqual(tasks.map(t=>t.checked),[false,false,true]);
assert.match(el.querySelector("blockquote").textContent,/如果下雨/);
assert.equal(el.lastElementChild.tagName,"TIME");
assert(!el.querySelector(".reply-md time"));
for(const kind of ["mine","failed"]){
  const message = bubble("test",sample,kind,null);
  assert.equal(message.querySelector("p").textContent,sample);
  assert.equal(message.querySelector("use")?.getAttribute("href"),kind==="failed"?"#rw-warn":undefined);
  assert.equal(message.querySelector("h1, .reply-md, time"),null);
}
const other = reply("3. 编号\n4. 另一个\n\n|物品|件数|\n|---|---:|\n|纸笔|2|\n\n*斜体* ~~划掉~~ `a < b`\n换行 &amp; 例子\n\n---\n\n```html\n**保留** <b>x</b>\n```");
assert.equal(other.querySelector("ol").start,3);
assert.equal(other.querySelector(".table-wrap table td.right").textContent,"2");
assert.equal(other.querySelector("pre code").textContent,"**保留** <b>x</b>");
for (const tag of ["em","del","br","hr","th","p code"]) assert(other.querySelector(tag), tag);
assert.match(other.textContent,/换行 & 例子/);
const inert=reply('[说明](https://example.org/a?x=1&amp;y=2) [拒绝](javascript:alert) [文件](file:///abc)\n\n![路线图](https://example.org/photo.png)\n\n<script>bad()</script>\n\n<img src=x onerror=bad()>');
assert.equal(inert.querySelectorAll("script,iframe,object,img,svg,[onerror],style").length,0);
assert(inert.textContent.includes("<script>bad()</script>"));
assert.deepEqual([...inert.querySelectorAll("a")].map(a=>a.href),["https://example.org/a?x=1&y=2","https://example.org/photo.png"]);
assert([...inert.querySelectorAll("a")].every(a=>a.rel.includes("noopener") && a.rel.includes("noreferrer")));
assert.equal(reply("未完\n\n```\n**尚未闭合**").querySelector("pre code").textContent,"**尚未闭合**");
assert.equal(reply("正文\n第二行").querySelectorAll("br").length,1);
assert.equal(reply("# 后续回复").querySelector("h1").textContent,"后续回复");
console.log("PASS Markdown reply, list states, clocks, literal input/errors, code, table, links, raw HTML and partial fences");
const sent=bubble("你","旧转录不应出现","mine",1798105124,[
  {kind:"text",text:"开头🙂 "},
  {kind:"voice",millis:1001,transcript:"隐藏语音文本",corrected:"隐藏纠正文本"},
  {kind:"voice",millis:3601000},
  {kind:"text",text:" 后\n附件"},
  {kind:"file",name:"<img src=x>.pdf"},
  {kind:"file",name:"普通音频.wav"},
  {kind:"text",text:"结尾"}
]);
const sentBody=sent.querySelector("p");
assert.equal(sentBody.textContent,"开头🙂 语音 00:02语音 01:00:01 后\n附件<img src=x>.pdf普通音频.wav结尾");
assert.deepEqual([...sentBody.querySelectorAll("use")].map(x=>x.getAttribute("href")),["#rw-mic","#rw-mic","#file-icon-pdf","#file-icon-audio"]);
assert.equal(sentBody.querySelectorAll(".sent-part").length,4);
assert(!/旧转录|隐藏/.test(sent.outerHTML));
assert(!sent.querySelector("img,script,button,a"));
assert.equal(sent.lastElementChild.tagName,"TIME");
console.log("PASS sent inline parts, duration, plain file names, newline and hidden legacy speech");
const button = window.document.createElement("button");
button.innerHTML = '<svg><use href="#rw-send"/></svg>';
const indicator=window.eval("(send)=>{"+script.slice(script.indexOf("function sendIndicator("),script.indexOf("function updateControls("))+";return sendIndicator;}")(button);
for(const busy of [true,true,false]){
  indicator(busy);
  assert.equal(button.textContent,"");
  assert.equal(button.getAttribute("aria-busy"),String(busy));
  assert.equal(button.getAttribute("aria-label"),busy?"发送中":"发送");
  assert.equal(button.querySelector("use").getAttribute("href"),busy?"#rw-spinner":"#rw-send");
  assert.equal(button.querySelector("svg").classList.contains("spinner"),busy);
}
const list=window.document.createElement("div");
const welcome=window.document.createElement("div");
const render=window.eval("(list,bubble,el,media={retry(){}},isArchived=()=>false,readObserver=null,onScreen=new Set())=>{"+script.slice(end,script.indexOf("function size()",end))+
  script.slice(script.indexOf("function label(tag,text,cls)"),script.indexOf("// Match the desktop picker."))+";return render;}")(list,bubble,()=>welcome);
const itemRef="rwfile:"+"a".repeat(32);
render([{state:"running",question:itemRef}],true);
assert.equal(list.querySelector(".mine p").textContent,itemRef);
assert.equal(list.querySelector(".mine a, .mine button"),null);
for(const state of ["queued","connecting","opening","running","suspended","pausing","finishing"]){
  render([{state,parts:[{kind:"voice",millis:3000}],at:1798105124,answer:""}],true);
  assert.equal(list.childElementCount,1,state);
  assert.equal(list.querySelectorAll(".mine .sent-part").length,1);
  assert.equal(list.querySelectorAll("time").length,1);
}
render([{state:"running",question:"第一条",answer:"",contextAfter:true},
        {state:"completed",question:"第二条",answer:"正在处理是原文"},
        {state:"failed",question:"第三条",answer:"转录失败"},
        {state:"cancelled",question:"第四条",answer:"已取消"}],false);
assert.equal(list.querySelectorAll(".mine").length,4);
assert.equal(list.querySelectorAll(".failed").length,1);
assert.equal(list.querySelector(".mine .cancelled").textContent,"已取消");
assert.equal(list.querySelectorAll(".context-after").length,1);
assert.equal(list.querySelector(".reply-md").textContent,"正在处理是原文");
assert.equal(list.querySelectorAll(".pending").length,0);
console.log("PASS fixed send icon toggles and no pending bubbles, original text, errors and separators intact");
window.close();
