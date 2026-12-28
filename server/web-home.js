// Wait for the chat script to select the layout. Even a tap can trigger focus-visible on phones.
document.addEventListener("DOMContentLoaded",()=>{
  if(document.documentElement.classList.contains("handset"))return;
  const tip=document.getElementById("rw-tip");
  let anchor,delay;
  function hide(event){
    // WebKit may report a scroll as the chat restores its position during a refresh.
    if(event?.type==="scroll"&&event.target.id==="history"&&anchor?.matches(".host-fold,.host-status"))return;
    clearTimeout(delay);
    tip.hidden=true;
    anchor=null;
  }
  function hint(event){
    if(event.pointerType==="touch")return;
    const target=event.target.closest("[data-tip]");
    if(!target||target===anchor||!target.dataset.tip)return;
    hide();
    anchor=target;
    delay=setTimeout(()=>{
      if(!target.isConnected||!target.getClientRects().length){hide();return}
      (target.closest("dialog[open]")||document.body).append(tip);
      tip.textContent=target.dataset.tip;
      tip.hidden=false;
      const box=target.getBoundingClientRect(),w=tip.offsetWidth,h=tip.offsetHeight;
      const above=box.top-h-6;
      tip.style.left=Math.max(6,Math.min(innerWidth-w-6,box.left+(box.width-w)/2))+"px";
      tip.style.top=(above<5?box.bottom+6:above)+"px";
    },420);
  }
  document.addEventListener("pointerover",hint);
  document.addEventListener("focusin",e=>{if(e.target.matches(":focus-visible"))hint(e)});
  document.addEventListener("pointerout",e=>{if(anchor&&!anchor.contains(e.relatedTarget))hide()});
  for(const type of ["focusout","pointerdown","keydown","scroll","close"])
    document.addEventListener(type,hide,true);
  window.addEventListener("resize",hide);
  window.addEventListener("hashchange",hide);
},{once:true});
(()=>{
  const button=document.getElementById("install"),help=document.getElementById("install-help");
  const standalone=matchMedia("(display-mode: standalone)");
  const ios=/iPad|iPhone|iPod/.test(navigator.userAgent)||(navigator.platform==="MacIntel"&&navigator.maxTouchPoints>1);
  const mobile=ios||navigator.userAgentData?.mobile||/Android|Mobile/i.test(navigator.userAgent);
  let installPrompt=null;
  const standaloneApp=()=>!!navigator.standalone||standalone.matches;
  const display=()=>{button.hidden=standaloneApp()||(!mobile&&!installPrompt)};
  if(window.isSecureContext&&"serviceWorker" in navigator)
    navigator.serviceWorker.register("/sw.js",{scope:"/",updateViaCache:"none"}).catch(()=>{});
  window.addEventListener("beforeinstallprompt",e=>{
    if(ios||standaloneApp()||typeof e.prompt!=="function")return;
    e.preventDefault();installPrompt=e;display();
  });
  window.addEventListener("appinstalled",()=>{installPrompt=null;button.hidden=true;if(help.open)help.close()});
  standalone.addEventListener("change",display);
  display();
  button.addEventListener("click",async()=>{
    if(!ios&&installPrompt){
      const pending=installPrompt;installPrompt=null;display();
      try{await pending.prompt();return}catch{}
    }
    document.getElementById("install-secure").hidden=window.isSecureContext;
    document.getElementById("install-note").textContent=ios
      ?"用 Safari 打开，点「分享」→「添加到主屏幕」，如有「作为网页 App 打开」请开启，然后点「添加」。"
      :mobile?"用 Chrome 打开，点右上角菜单，选择「添加到主屏幕」或「安装应用」，按提示确认。"
      :"请在浏览器地址栏或菜单中选择安装应用，按提示确认。";
    help.showModal();
  });
})();
