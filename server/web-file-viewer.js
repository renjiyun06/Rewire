// Instantiate the bundled lexers on first use. The project text is never
// executed or parsed as HTML, even when the file itself contains markup.
let projectHighlighter;
function syntaxEngine(){
  if(!projectHighlighter){
    /* @HIGHLIGHT@ */
    projectHighlighter=ProjectSyntax.default;
  }
  return projectHighlighter;
}
function fileLanguage(name){
  const lower=name.toLowerCase();
  if(/^dockerfile(?:\.|$)/.test(lower))return "dockerfile";
  if(lower==="makefile")return "makefile";
  if(!lower.includes("."))return "";
  const ext=lower.split(".").pop();
  const aliases=new Map([
    ["st","smalltalk"],["md","markdown"],["mdown","markdown"],["mdx","markdown"],
    ["js","javascript"],["mjs","javascript"],["cjs","javascript"],["jsx","javascript"],
    ["ts","typescript"],["mts","typescript"],["cts","typescript"],["tsx","typescript"],
    ["rs","rust"],["py","python"],["pyw","python"],["rb","ruby"],["cs","csharp"],
    ["h","c"],["cc","cpp"],["hpp","cpp"],["sh","bash"],["zsh","bash"],["ps1","powershell"],
    ["html","xml"],["htm","xml"],["svg","xml"],["vue","xml"],["svelte","xml"],
    ["yml","yaml"],["toml","ini"],["kt","kotlin"],["kts","kotlin"],["jsonc","json"],
    ["patch","diff"],["m","objectivec"],["pl","perl"],["tex","latex"]
  ]);
  return aliases.get(ext)||ext;
}
function colorSource(code,source,language){
  code.textContent=source;
  if(!language||source.length>131072||!source)return;
  try{
    const engine=syntaxEngine();
    if(!engine.getLanguage(language))return;
    const value=engine.highlight(source,{language,ignoreIllegals:true}).value;
    // Accept only the library's token classes, never a URL, event handler
    // or arbitrary tag. On any mismatch preserve the exact source.
    if(value.replace(/<span class="[\w -]+">|<\/span>/g,"").includes("<"))return;
    const template=document.createElement("template");
    template.innerHTML=value;
    if(template.content.textContent!==source)return;
    code.replaceChildren(template.content);
  }catch{/* Keep the plain source if the lexer fails. */}
}
function createFileViewer(request){
  const dialog=el("file-viewer"),body=el("file-body"),title=el("file-name");
  const folder=el("file-location"),refresh=el("file-refresh");
  const modes=dialog.querySelector(".file-modes"),raw=el("file-raw"),rendered=el("file-rendered");
  const chat=room.querySelector(".conversation");
  if(!handset)chat.append(dialog);
  let file=null;
  const buttons=()=>picker.querySelectorAll("button[data-preview]");
  function mark(){
    for(const b of buttons()){
      if(b.dataset.preview===file?.key)b.setAttribute("aria-current","page");
      else b.removeAttribute("aria-current");
    }
  }
  function cover(active){
    room.classList.toggle("viewing-file",active);
    if(!handset)for(const node of chat.children)if(node!==dialog)node.inert=active;
    mark();
  }
  function valid(item){
    const group=find(item.owner)?.group;
    return canWrite&&group?.projectBinding===item.binding&&group?.projects?.some(p=>p.id===item.project);
  }
  function close(focus=false){
    if(!file)return;
    const {key,controller}=file;
    file=null;controller?.abort();
    dialog.close();cover(false);
    body.replaceChildren();title.textContent=title.title=folder.textContent=folder.title="";
    if(focus){
      if(!handset&&singleColumn())toggle(true);
      const origin=[...buttons()].find(b=>b.dataset.preview===key);
      origin?.focus({preventScroll:true});
    }
  }
  function message(text,retry=false){
    const note=label("div","","file-message");
    note.setAttribute("role","status");
    if(!retry&&refresh.disabled)note.append(actionIcon("spinner","spinner"));
    note.append(label("p",text));
    if(retry){
      const button=label("button","重试");
      button.type="button";button.addEventListener("click",read);note.append(button);
    }
    body.replaceChildren(note);
  }
  function showSource(source){
    if(!file||typeof file.text!=="string")return;
    const {text,lines,language}=file;
    raw.setAttribute("aria-pressed",String(source));
    rendered.setAttribute("aria-pressed",String(!source));
    if(!text){message("空文件");return}
    if(!source&&language==="markdown"){
      const article=replyBody(text,[]);
      article.classList.add("file-markdown");
      let budget=131072;
      for(const code of article.querySelectorAll("pre code[data-language]")){
        const value=code.textContent;
        budget-=value.length;
        if(budget<0)break;
        colorSource(code,value,code.dataset.language);
      }
      body.replaceChildren(article);
    }else{
      const pre=label("pre","","file-source"),code=label("code","");
      const gutter=label("span",Array.from({length:lines},(_,i)=>i+1).join("\n"),"file-lines");
      gutter.setAttribute("aria-hidden","true");
      colorSource(code,text,language);
      pre.append(gutter,code);body.replaceChildren(pre);
    }
    body.scrollTo(0,0);
  }
  async function read(){
    if(!file||!valid(file)){close();return}
    const item=file;
    item.controller?.abort();
    const task=item.controller=new AbortController();
    modes.hidden=true;refresh.disabled=true;
    delete item.text;
    message("正在读取…");
    try{
      if(!find(item.owner).group.projectRead)throw Error("请将项目所在主机的代理升级到 v0.36.0 或更高版本后重试。");
      const {page}=await request(item,{op:"project-read",project:item.project,parts:item.parts},task);
      if(file!==item||task!==item.controller||!valid(item))return;
      if(typeof page?.data!=="string"||page.data.length>524288)throw Error("文件预览数据无效。");
      const name=item.parts.at(-1);
      if(page.kind==="png"&&page.data.startsWith("iVBORw0KGgo")){
        const image=new Image();
        image.alt=name;image.src="data:image/png;base64,"+page.data;
        image.addEventListener("error",()=>{
          if(file===item&&task===item.controller)message("图片无法显示。",true);
        });
        const frame=label("div","","file-image");frame.append(image);
        body.replaceChildren(frame);
      }else if(page.kind==="text"){
        const bytes=Uint8Array.from(atob(page.data),c=>c.charCodeAt(0));
        if(bytes.length>262144)throw Error("文本超过 256 KiB。");
        item.text=new TextDecoder("utf-8",{fatal:true}).decode(bytes).replace(/\r\n?/g,"\n");
        item.lines=item.text.split("\n").length;
        item.language=fileLanguage(name);
        modes.hidden=item.language!=="markdown"||!item.text;
        showSource(modes.hidden||item.source);
      }else throw Error("暂不支持预览此文件。");
    }catch(error){
      if(file===item&&task===item.controller){
        message(error.message||"文件读取失败。",true);
      }
    }finally{
      if(file===item&&task===item.controller)refresh.disabled=false;
    }
  }
  function open(group,project,parts,key){
    if(!canWrite||!group.projectBinding)return;
    const name=parts.at(-1);
    file?.controller?.abort();
    if(!handset){
      if(direct?.active())direct.leave();
      hostPage.close();closePanel();
      if(singleColumn())toggle(false);
      media.leave();
    }
    file={owner:hostId(group),binding:group.projectBinding,project:project.id,parts,key,source:false};
    folder.textContent=folder.title=[project.name,...parts.slice(0,-1)].join(" / ");
    title.textContent=name;
    title.title=folder.textContent+" / "+name;
    el("file-icon").replaceChildren(fileTypeIcon(name,"session-symbol"));
    cover(true);
    if(!dialog.open)handset?dialog.showModal():dialog.show();
    title.focus({preventScroll:true});
    read();
  }
  function reconcile(){if(file&&!valid(file))close()}
  for(const mode of [raw,rendered])mode.addEventListener("click",()=>{
    if(file){file.source=mode===raw;showSource(file.source)}
  });
  refresh.addEventListener("click",read);
  el("file-close").addEventListener("click",()=>close(true));
  el("file-back").addEventListener("click",()=>close(true));
  dialog.addEventListener("cancel",e=>{e.preventDefault();close(true)});
  dialog.addEventListener("close",()=>{if(!dialog.open)close()});
  return {open,close,reconcile,active:()=>file?.key};
}
