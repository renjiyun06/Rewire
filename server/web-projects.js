// Filesystem requests use the machine binding. Project icons are metadata:
// use the outline binding and an icon version, even when the host is offline.
function createProjects(){
  const dialog=el("project-dialog"),form=el("project-form"),name=el("project-name"),path=el("project-path");
  const up=el("project-up"),go=el("project-go"),choices=el("project-choices"),save=el("project-save");
  const status=el("project-message"),icons=el("project-icons"),cancel=el("project-cancel");
  const grid=el("project-grid"),tabs=el("project-icon-groups"),more=el("project-more");
  const upload=el("project-upload"),file=el("project-file"),photo=el("project-photo");
  const quick=["code","book","layers","terminal","database","globe","palette","box"];
  const branches=new Map(),preview=createFileViewer(request);
  let edit=null;
  const failure={
    "preview-legacy":"请将项目所在主机的代理升级至 v0.36.0 或更高版本。",
    "file-size":"文件过大。文本上限 256 KiB，图片上限 8 MiB。",
    "file-unsupported":"暂不支持这种文件或编码。可预览 UTF-8 文本、PNG、JPEG 和 WebP 图片。",
    "host-offline":"主机离线，上线后可重试。","project-missing":"目录不存在，或已移到其他位置。",
    "project-denied":"目录不在允许范围内，或代理没有读取权限。","project-exists":"这台主机已有同名项目，请换个名称。",
    "project-timeout":"主机未及时响应，请重试。","project-full":"这台主机的项目数已达上限。",
    "invalid-appearance":"请检查名称和图标。",restricted:"当前设备无权浏览目录。",
    "stale-project":"项目图标已在别处更新，请重新打开。","stale-group":"项目列表已变化，请重新打开。",
    reconnected:"主机连接已变化，请重新选择。",busy:"主机繁忙，请稍后重试。"
  };
  const unavailable=g=>g?.ready||g?.sessions?.some(s=>s.online)
    ?"请将目标主机的代理升级至 v0.30.0 或更高版本。":failure["host-offline"];
  function selectIcon(key){
    edit.icon=key;edit.error="";
    el("project-preview").replaceChildren(sessionIcon(key));
    photo.setAttribute("aria-pressed",String(key===edit.photo));
    for(const radio of grid.querySelectorAll("input"))radio.checked=radio.value===key;
    validate();
  }
  function drawIcons(){
    const {expanded,category,icon}=edit;
    more.setAttribute("aria-expanded",String(expanded));
    more.querySelector("span").textContent=expanded?"收起":"更多图标";
    tabs.hidden=!expanded;
    for(const tab of tabs.children)tab.setAttribute("aria-pressed",String(tab.textContent===category));
    const keys=expanded?[...symbols.keys()].filter(k=>symbols.get(k).dataset.group===category):quick.slice();
    if(!expanded&&symbols.has(icon)&&!keys.includes(icon))keys[keys.length-1]=icon;
    grid.replaceChildren();
    for(const key of keys){
      const item=label("label",""),control=label("input","");
      control.type="radio";control.name="icon";control.value=key;control.checked=key===icon;
      item.title=symbols.get(key).dataset.title;
      control.setAttribute("aria-label",item.title);
      control.addEventListener("change",()=>selectIcon(key));
      item.append(control,sessionIcon(key));grid.append(item);
    }
  }
  for(const category of categories)tabs.append(button(category,()=>{
    edit.category=category;drawIcons();
  }));
  more.addEventListener("click",()=>{
    edit.expanded=!edit.expanded;
    if(edit.expanded)edit.category=symbols.get(edit.icon)?.dataset.group||edit.category;
    drawIcons();
  });
  function setPhoto(key){
    edit.photo=key;
    photo.hidden=!key;photo.replaceChildren();
    if(key)photo.append(sessionIcon(key));
    upload.querySelector("span").textContent=key?"更换图片":"上传图标";
  }
  photo.addEventListener("click",()=>selectIcon(edit.photo));
  upload.addEventListener("click",()=>file.click());
  file.addEventListener("change",async()=>{
    const draft=edit,image=file.files[0];
    file.value="";
    if(!draft||!image||draft.loading||draft.saving)return;
    draft.loading=true;draft.error="";validate();
    try{
      const key=await thumbnail(image);
      if(draft!==edit||!dialog.open)return;
      setPhoto(key);selectIcon(key);
    }catch(e){draft.error=e.message||"图片处理失败，请重试。"}
    finally{draft.loading=false;if(draft===edit)validate()}
  });
  async function request({owner,binding},packet,ac=new AbortController()){
    const timer=setTimeout(()=>ac.abort(),8000);
    try{
      const res=await sessionFetch({method:"POST",cache:"no-store",signal:ac.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1",
          "X-Rewire-Session":owner,"Content-Type":"application/json"},
        body:JSON.stringify({...packet,binding})});
      const data=await res.json();
      if(!res.ok||!data.ok){
        if(packet.op==="project-read"){
          if(data.reason==="project-missing")throw Error("文件不存在，可能已被移动或删除。");
          if(data.reason==="project-denied")throw Error("代理无法访问此文件。请检查读取权限、目录范围和链接。");
        }
        throw Error(failure[data.reason]||"请求失败，请重试。");
      }
      const group=find(owner)?.group;
      const current=packet.op==="project-icon"?group?.outline?.binding:group?.projectBinding;
      if(!canWrite||data.owner!==owner||data.binding!==binding||current!==binding)
        throw Error(failure.reconnected);
      return data;
    }catch(e){
      if(e.name==="AbortError"||e instanceof TypeError)throw Error("连接中断，请重试。");
      throw e;
    }finally{clearTimeout(timer)}
  }
  function validate(){
    if(!edit)return;
    const group=find(edit.owner)?.group,busy=edit.reading||edit.saving||edit.loading;
    const project=edit.project,live=project&&group?.projects?.find(p=>p.id===project.id);
    const stale=!canWrite||edit.binding!==(project?group?.outline?.binding:group?.projectBinding);
    const changed=project&&(!live||live.iconVersion!==project.iconVersion);
    const title=name.value.trim();
    const invalid=!project&&([...title].length>64||/[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]/u.test(title));
    const duplicate=!project&&group?.projects?.some(p=>p.name===title);
    status.textContent=stale?failure[project?"stale-group":"reconnected"]:changed&&!edit.saving?failure["stale-project"]:
      edit.error||(edit.loading?"正在处理图片…":invalid?"名称限 1–64 个单行字符。":
      duplicate?failure["project-exists"]:project?"":"浏览当前目录和子目录，仅显示名称和类型。");
    up.disabled=!!busy||stale||!edit.page?.path;
    go.disabled=!!busy||stale;
    path.disabled=!!project||!!busy||stale;
    name.disabled=!!project||!!edit.saving;
    icons.disabled=!!edit.loading||!!edit.saving||!!changed||stale;
    cancel.disabled=!!edit.saving;
    save.disabled=!!busy||stale||!!changed||invalid||!!duplicate||
      (project?edit.icon===project.icon:!title||!path.value.trim());
    save.textContent=project?(edit.saving?"正在保存…":"保存"):(edit.saving?"正在创建…":"创建项目");
  }
  function button(title,fn){
    const b=label("button",title);b.type="button";b.addEventListener("click",fn);return b;
  }
  function showChoices(){
    const page=edit.page;
    choices.replaceChildren();
    if(!page)return;
    for(const [entry] of page.items){
      const target=!page.path||page.path.endsWith(page.separator)?page.path+entry:page.path+page.separator+entry;
      const b=button("",()=>pick(target));
      b.title=target;
      b.append(sessionIcon("folder"),label("span",entry,"pick-name"),actionIcon("chevron-right"));
      choices.append(b);
    }
    if(!page.items.length)choices.append(label("p",page.path?"当前目录没有可选的子目录":"暂无可选目录"));
    if(page.next!=null)choices.append(button("加载更多目录",()=>pick(page.path,page.next)));
  }
  async function pick(value,offset=0){
    const draft=edit;
    if(!draft||draft.reading||draft.saving)return;
    draft.reading=true;draft.error="";
    const scroll=offset?choices.scrollTop:0;
    choices.replaceChildren(label("p","正在读取目录…"));validate();
    try{
      const {page}=await request(draft,{op:"project-pick",path:value,offset});
      if(edit!==draft)return;
      if(offset)page.items=draft.page.items.concat(page.items);
      draft.page=page;
      path.value=page.path;
      path.scrollLeft=path.scrollWidth;
    }catch(e){draft.error=e.message}
    finally{
      if(edit===draft){
        draft.reading=false;showChoices();choices.scrollTop=scroll;validate();
      }
    }
  }
  function open(owner,projectId){
    const group=find(owner)?.group;
    if(!canWrite||!group)return;
    const project=projectId&&group.projects?.find(p=>p.id===projectId);
    if(projectId&&(!project||!group.outline?.binding)){notice(failure["stale-group"]);return}
    if(!project&&!group.projectBinding){notice(unavailable(group));return}
    const icon=project?.icon||quick[0];
    edit={owner,project,binding:project?group.outline.binding:group.projectBinding,
      icon,expanded:!!project,category:symbols.get(icon)?.dataset.group||categories[0]};
    el("project-title").textContent=project?"更换项目图标":"新建项目";
    el("project-host").textContent=agentTitle(group);
    el("project-name-label").hidden=name.hidden=el("project-directory").hidden=!!project;
    el("project-current").hidden=!project;
    el("project-current").textContent=project?.name||"";
    name.value=path.value=file.value="";
    setPhoto(isPhoto(icon)?icon:null);drawIcons();selectIcon(icon);
    dialog.showModal();el("project-body").scrollTop=0;
    if(project||handset)el("project-title").focus({preventScroll:true});
    else name.focus();
    if(!project)pick("");
  }
  up.addEventListener("click",()=>pick(edit.page.parent));
  go.addEventListener("click",()=>pick(path.value));
  path.addEventListener("keydown",e=>{
    if(e.key==="Enter"&&!e.isComposing){e.preventDefault();pick(path.value)}
  });
  form.addEventListener("input",()=>{if(edit){edit.error="";validate()}});
  cancel.addEventListener("click",()=>dialog.close());
  onBackdrop(dialog,()=>{if(!edit?.saving)dialog.close()});
  dialog.addEventListener("cancel",e=>{if(edit?.saving)e.preventDefault()});
  dialog.addEventListener("close",()=>{
    if(dialog.open)return;
    edit=null;choices.replaceChildren();name.value=path.value=file.value="";
    photo.replaceChildren();el("project-preview").replaceChildren();
  });
  form.addEventListener("submit",async e=>{
    e.preventDefault();validate();
    if(!edit||save.disabled)return;
    const draft=edit;
    draft.saving=true;draft.error="";validate();
    try{
      if(draft.project){
        const {project}=await request(draft,{op:"project-icon",project:draft.project.id,
          iconVersion:draft.project.iconVersion??0,icon:draft.icon});
        if(edit!==draft)return;
        if(project?.id!==draft.project.id||project.icon!==draft.icon)throw Error(failure["stale-project"]);
        const group=find(draft.owner).group;
        group.projects=group.projects.map(p=>p.id===project.id&&(p.iconVersion??0)<=project.iconVersion?project:p);
        dialog.close();repaint();sync();
        return;
      }
      const {project}=await request(draft,{op:"project-create",path:path.value,
        name:name.value.trim(),icon:draft.icon});
      if(edit!==draft)return;
      const group=find(draft.owner).group;
      if(!group.projects.some(p=>p.id===project.id))group.projects.push(project);
      if(group.outline?.projectGroups&&!group.outline.folders.some(f=>f.id===project.id))
        group.outline.folders.push({id:project.id,name:project.name,parent:"",project:true});
      dialog.close();
      if(foldedHosts.has(draft.owner))setHostFold(draft.owner,false);
      expand(group,project,[]);
      sync();
      [...picker.querySelectorAll("[data-project]")].find(b=>b.dataset.project===project.id)?.scrollIntoView({block:"nearest"});
    }catch(e){draft.error=e.message}
    finally{draft.saving=false;validate()}
  });

  function reconcile(){
    preview.reconcile();
    for(const [key,state] of branches){
      const group=find(state.owner)?.group;
      if(!canWrite||state.binding!==group?.projectBinding||!group.projects?.some(p=>p.id===state.project))
        branches.delete(key);
    }
    if(!canWrite&&dialog.open)dialog.close();
    validate();
  }
  const keyFor=(project,parts)=>JSON.stringify([project.id,...parts]);
  function repaint(){signature="";drawPicker()}
  function fold(project,parts){
    for(const [key,state] of branches){
      if(state.project===project.id&&parts.every((v,i)=>v===state.parts[i]))branches.delete(key);
    }
  }
  async function expand(group,project,parts,offset=0){
    const owner=hostId(group),key=keyFor(project,parts);
    if(!group.projectBinding){notice(unavailable(group));return}
    const old=branches.get(key);
    if(!offset)fold(project,parts);
    const state={owner,binding:group.projectBinding,project:project.id,parts,loading:true,
      items:offset?old.items:[],next:offset||null};
    branches.set(key,state);repaint();
    try{
      const {page}=await request(state,{op:"project-list",project:project.id,parts,offset});
      state.items.push(...page.items);state.next=page.next;state.skipped=page.skipped;
    }catch(e){state.error=e.message}
    finally{state.loading=false;if(branches.get(key)===state)repaint()}
  }
  function files(group,project,container,level=1){
    function directory(parts,box){
      const key=keyFor(project,parts),state=branches.get(key),root=!parts.length;
      const title=root?(level?"项目文件":project.name):parts.at(-1);
      const row=label("div","","project-row"),toggle=button("",()=>{
        if(state){fold(project,parts);repaint()}
        else expand(group,project,parts);
      });
      row.style.setProperty("--level",level+parts.length);
      toggle.dataset.branch=key;
      branchTitle(toggle,!!state,root&&!level?project.icon:"folder",title);
      toggle.title=root?project.path:title;
      if(root){
        if(level){
          toggle.dataset.files=project.id;
          toggle.setAttribute("aria-label","项目文件（只读）");
          toggle.title="只读 · "+project.path;
        }else toggle.dataset.project=project.id;
        if(!group.projectBinding)toggle.append(label("small",group.ready?"需升级":"离线"));
      }
      row.append(toggle);box.append(row);
      if(!state)return;
      if(!state.loading){
        const reload=button("",()=>expand(group,project,parts));
        reload.className="project-refresh";reload.title="刷新目录";
        reload.setAttribute("aria-label","刷新 "+title);reload.append(actionIcon("reset"));row.append(reload);
      }
      const body=label("div","","project-children");
      body.style.setProperty("--level",level+parts.length+1);
      body.setAttribute("role","group");body.setAttribute("aria-label",title);box.append(body);
      for(const [name,kind] of state.items){
        if(kind==="dir"){directory([...parts,name],body);continue}
        const leaf=label(kind==="file"?"button":"div","","project-leaf");
        if(kind==="file"){
          const path=[...parts,name];
          leaf.type="button";leaf.dataset.preview=keyFor(project,path);
          leaf.setAttribute("aria-controls","file-viewer");
          if(handset)leaf.setAttribute("aria-haspopup","dialog");
          if(preview.active()===leaf.dataset.preview)leaf.setAttribute("aria-current","page");
          leaf.addEventListener("click",()=>preview.open(group,project,path,leaf.dataset.preview));
        }
        leaf.title=kind==="file"?name:name+" · 链接或特殊文件，无法展开";
        const glyph=kind==="file"?fileTypeIcon(name,"session-symbol"):sessionIcon("link");
        leaf.append(glyph,label("span",name,"pick-name"));
        body.append(leaf);
      }
      const info=state.loading?"正在读取…":state.error||(state.skipped?"部分条目无法显示":!state.items.length?"空目录":"");
      if(info)body.append(label("p",info,"project-info"));
      if(!state.loading&&(state.error||state.next)){
        const b=button(state.error?"重试":"加载更多",()=>expand(group,project,parts,state.next||0));
        b.className="project-more";body.append(b);
      }
    }
    directory([],container);
  }
  function draw(group,block){
    for(const project of group.projects||[]){
      const tree=label("div","","project-tree");
      block.append(tree);files(group,project,tree,0);
    }
  }
  return {open,draw,files,reconcile,preview};
}
