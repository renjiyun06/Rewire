// This script is included only by the authenticated Web entry point.
(()=>{
  const user=document.body.dataset.webUser;
  const login=document.getElementById("web-login");
  const changed="rewire.web.identity";
  function reopen(notify=false){
    // Remove the old document even if the next navigation fails or goes offline.
    document.documentElement.hidden=true;
    document.title="Rewire";
    try{sessionStorage.removeItem("rewire.tab.session.v1")}catch{}
    try{sessionStorage.removeItem("rewire.tab.chat.v1")}catch{}
    if(notify)try{localStorage.setItem(changed,crypto.randomUUID())}catch{}
    location.replace("/");
  }
  window.addEventListener("storage",e=>{if(e.key===changed)reopen()});
  window.addEventListener("pagehide",()=>{document.documentElement.hidden=true});
  window.addEventListener("pageshow",e=>{if(e.persisted)reopen()});
  window.addEventListener("rewire-sign-in",()=>reopen());
  async function submit(body){
    return fetch("/",{method:"POST",credentials:"same-origin",cache:"no-store",redirect:"error",
      headers:{"X-Rewire":"web-account","Content-Type":"application/json"},
      body:JSON.stringify(body),signal:AbortSignal.timeout(15000)});
  }
  if(login){
    const field=login.elements.password,button=login.querySelector('[type="submit"]');
    const message=document.getElementById("web-notice"),show=document.getElementById("web-eye");
    if(user){
      document.title="Rewire · 账号";
      document.getElementById("web-identity").textContent=user;
      const phone=!!navigator.userAgentData?.mobile||/Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent)||
        (navigator.platform==="MacIntel"&&navigator.maxTouchPoints>1);
      if(!phone&&window.mountRewireChats)window.mountRewireChats();
      else document.getElementById("web-empty").hidden=false;
    }else{
      login.hidden=false;
      show.addEventListener("click",()=>{
        const visible=field.type==="password";
        field.type=visible?"text":"password";
        show.setAttribute("aria-pressed",String(visible));
        show.setAttribute("aria-label",visible?"隐藏密码":"显示密码");
      });
      login.addEventListener("input",()=>{message.textContent=""});
      login.addEventListener("submit",async e=>{
        e.preventDefault();
        if(button.disabled)return;
        button.disabled=true;
        button.textContent="正在登录…";
        message.textContent="";
        try{
          const response=await submit({op:"login",name:login.elements.username.value.trim(),password:field.value});
          if(response.status===204){field.value="";reopen(true);return}
          if(response.status===429)message.textContent="尝试次数过多，请一分钟后再试。";
          else if([400,401].includes(response.status)){
            message.textContent="用户名或密码不正确，请重试。";
            field.select();
          }else message.textContent="暂时无法登录，请稍后重试。";
        }catch{message.textContent="连接失败，请检查网络后重试。"}
        finally{button.disabled=false;button.textContent="登录"}
      });
      return;
    }
  }
  if(!login){
    const button=document.getElementById("web-logout").content.firstElementChild;
    const menu=document.getElementById("app-menu");
    if(menu){
      button.setAttribute("role","menuitem");
      menu.append(button);
    }else document.querySelector("#phone-actions p").before(button);
  }
  for(const el of document.querySelectorAll("[data-web-name]"))el.textContent=user;
  let leaving=false;
  for(const el of document.querySelectorAll("[data-web-logout]")){
    el.hidden=false;
    el.addEventListener("click",async()=>{
      if(leaving)return;
      leaving=true;
      try{
        if((await submit({op:"logout"})).status!==204)throw Error();
        reopen(true);
      }catch{
        leaving=false;
        alert("未能退出登录，请检查网络后重试。");
      }
    });
  }
})();
