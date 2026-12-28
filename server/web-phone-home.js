// The unselected phone view and the switcher share one directory and all its actions.
function createPhoneHome(){
  const page=el("phone-home"),intro=el("home-intro"),status=el("home-status");
  const orbit=el("home-orbit"),canvas=orbit.querySelector("canvas"),signals=el("home-signals");
  const root=document.documentElement;
  intro.querySelector("h1").append(room.querySelector(".picker-head .wordmark"));
  let routes=[],last="";
  const resize=typeof ResizeObserver!=="undefined"?new ResizeObserver(paint):null;

  function show(retrying=false){
    if(page.hidden){
      // A slow first read may have left the switcher open over the loading view.
      if(phonePicker.open)closePicker();
      intro.querySelector("header").append(el("install"));
      mountPhoneDirectory(el("home-directory"));
      root.classList.add("at-home");
      page.hidden=false;
      resize?.observe(orbit);
    }
    if(document.title!=="Rewire")document.title="Rewire";
    // A poll can change a session's state without changing any of the host paths.
    routes=groups.map(g=>!retrying&&g.ready&&g.sessions.some(s=>s.online!==false));
    const online=routes.filter(Boolean).length,count=groups.reduce((n,g)=>n+g.sessions.length,0);
    const text=retrying?"正在重新连接…":groups.length?online+" 台主机在线　·　"+count+" 个会话":"等待主机上线";
    status.toggleAttribute("data-online",online>0);
    if(status.textContent!==text)status.textContent=text;
    paint();
  }
  function close(){
    if(page.hidden)return;
    resize?.disconnect();
    last="";
    root.classList.remove("at-home");
    page.hidden=true;
    mountPhoneDirectory(phonePicker);
    menuAppearance.after(el("install"));
    signals.replaceChildren();
    canvas.width=canvas.height=0;
    opener.focus({preventScroll:true});
  }
  function paint(){
    if(page.hidden)return;
    const w=orbit.clientWidth,h=orbit.clientHeight,dpr=Math.min(3,devicePixelRatio);
    const key=[w,h,dpr,routes].join("/");
    if(!w||!h||last===key)return;
    last=key;
    const ctx=canvas.getContext("2d");
    if(!ctx)return;
    canvas.width=Math.round(w*dpr);
    canvas.height=Math.round(h*dpr);
    // Draw the light field once in logical units. Only the small highlights travel.
    const scale=h/260,half=w/(2*scale),tau=2*Math.PI;
    ctx.scale(dpr,dpr);
    ctx.translate(w/2,h/2);
    ctx.scale(scale,scale);
    let seed=42;
    const random=()=>((seed=seed*16807%2147483647)/2147483647);
    function glow(x,y,r,color,opacity){
      const fill=ctx.createRadialGradient(x,y,0,x,y,r);
      fill.addColorStop(0,"rgba("+color+","+opacity+")");
      fill.addColorStop(1,"rgba("+color+",0)");
      ctx.fillStyle=fill;
      ctx.fillRect(x-r,y-r,2*r,2*r);
    }
    for(let i=0;i<470;i++){
      const x=(2*random()-1)*half,y=(2*random()-1)*130;
      const size=.22+random()**5*1.05;
      ctx.fillStyle="rgba(42,98,145,"+(.08+.54*random())+")";
      ctx.fillRect(x,y,size,size);
    }

    // A thread enters from the left or right and winds toward the same empty centre.
    function point(t,side,spread){
      const sweep=t*tau*(.95+spread*.12),entry=Math.exp(-sweep*1.65);
      const radius=57+(half-27)*entry+20*Math.exp(-sweep*.43)
        +spread*(12+11*Math.cos(2*sweep+.8))*(1-t*.8);
      const angle=sweep-.34+.21*spread*Math.cos(sweep*1.3)+.15*Math.cos(sweep);
      return [side*radius*Math.cos(angle),side*radius*Math.sin(angle)];
    }
    function strand(side,spread,width,color){
      ctx.strokeStyle=color;ctx.lineWidth=width;
      ctx.beginPath();
      for(let i=0;i<=180;i++)ctx.lineTo(...point(i/180,side,spread));
      ctx.stroke();
    }
    for(const side of [-1,1]){
      const hue=side===1?"26,76,150":"8,146,179";
      glow(-side*32,side*46,82,hue,.09);
      glow(side*124,side*46,65,hue,.065);
      for(let i=0;i<55;i++){
        const s=2*i/54-1;
        strand(side,s,.33,"rgba("+hue+","+(.09+.36*(1-Math.abs(s)))+")");
      }
      ctx.fillStyle="rgb("+hue+")";
      for(let i=0;i<3400;i++){
        const spread=(random()-.5)*3.4;
        const [x,y]=point(random(),side,spread);
        const size=.18+random()**4*.95;
        ctx.globalAlpha=.07+random()*.56;
        ctx.fillRect(x+random()*7-3.5,y+random()*7-3.5,size,size);
      }
      ctx.globalAlpha=1;
    }
    // Alternate banks. Offline hosts keep their line but emit no signal.
    const fragment=document.createDocumentFragment();
    for(let i=0;i<routes.length;i++){
      const side=i%2?-1:1,spread=Math.sin(i*2.4+.7)*.84,active=routes[i];
      strand(side,spread,.8,active?"#15589899":"#6e87953d");
      if(!active)continue;
      const pulse=label("i","");
      const path=[];
      for(let k=0;k<=80;k++){
        const [x,y]=point(k/80,side,spread);
        path.push((x*scale+w/2).toFixed(1)+" "+(y*scale+h/2).toFixed(1));
      }
      pulse.style.offsetPath='path("M'+path.join("L")+'")';
      pulse.style.animationDelay=-(i*2.4+1)+"s";
      fragment.append(pulse);
    }
    signals.replaceChildren(fragment);
  }
  return {show,close};
}
