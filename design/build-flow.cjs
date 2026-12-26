// Bake the approved 42C artwork once, independent of UI tokens. Runtime clients
// display the same pixels and never sample curves on the UI thread.
// Requires playwright-core and its Chromium build. Run from any directory.
const fs=require('node:fs'), path=require('node:path'), assert=require('node:assert/strict');
const {chromium}=require('playwright-core');
const root=path.resolve(__dirname,'..');
const mark=fs.readFileSync(path.join(root,'server/web-mark.svg'),'utf8');
const face=mark.match(/id="rw-42c-face" d="([^"]+)"/)[1];
assert(mark.includes('stroke-width="41"')&&mark.includes('rotate(120)')&&mark.includes('rotate(240)'));
function emit(file,data){
  const dst=path.join(root,file);
  if(process.argv.includes('--check'))assert(fs.readFileSync(dst).equals(data),'Stale asset '+file);
  else fs.writeFileSync(dst,data);
}
function ico(images){
  const dir=Buffer.alloc(6+images.size*16);
  dir.writeUInt16LE(1,2);dir.writeUInt16LE(images.size,4);
  let k=6,off=dir.length;
  for(const [size,data] of images){
    dir[k]=dir[k+1]=size%256;dir.writeUInt16LE(1,k+4);dir.writeUInt16LE(32,k+6);
    dir.writeUInt32LE(data.length,k+8);dir.writeUInt32LE(off,k+12);off+=data.length;k+=16;
  }
  return Buffer.concat([dir,...images.values()]);
}
function render(curve){
  const radius=20.5,TAU=2*Math.PI;
  const clamp=x=>x>1?1:x<0?0:x;
  const ease=x=>{x=clamp(x);return x*x*(3-2*x)};
  const mix=(a,b,k)=>a+(b-a)*k;
  const bell=x=>Math.exp(-x*x);
  
  const make=(tag,n)=>{const a=document.createElement(tag);if(n)a.width=a.height=n;return a};
  
  function metrics(){
    // The untouched SVG is stroked for coverage. A second, fine-grained centreline supplies coordinates only.
    const pts=[];
    function add(x,y){const p=pts.at(-1);pts.push({x,y,d:p?p.d+Math.hypot(x-p.x,y-p.y):0})}
    for(const [_,cmd,pairs] of curve.matchAll(/([MLC])([^MLC]+)/g)){
      const c=pairs.trim().split(/[\s,]+/).map(Number);
      if(cmd==="M"||cmd==="L")add(...c);
      else{
        const a=pts.at(-1),n=Math.max(4,Math.ceil(Math.hypot(c[4]-a.x,c[5]-a.y)/1.5));
        for(let i=1;i<=n;i++){
          const t=i/n,r=1-t,h=r*r*r,j=3*r*r*t,k=3*r*t*t,m=t*t*t;
          add(a.x*h+j*c[0]+k*c[2]+m*c[4],a.y*h+j*c[1]+k*c[3]+m*c[5]);
        }
      }
    }
    return pts
  }
  const pts=metrics();
  function geometry(n){
  
    const canvas=make("canvas",n),ctx=canvas.getContext("2d",{willReadFrequently:true}),scale=n/800,o=n/2;
    const path=new Path2D(curve);
    ctx.lineCap=ctx.lineJoin="round";ctx.lineWidth=2*radius;
    for(let f=0;f<3;f++){
      ctx.setTransform(scale,0,0,scale,o,o);ctx.rotate(f*TAU/3);ctx.stroke(path);
    }
    ctx.resetTransform();
    const mask=ctx.getImageData(0,0,n,n),data=mask.data;
    const map=new Int32Array(n*n).fill(-1);
    let count=0;
    for(let i=0;i<map.length;i++)if(data[i*4+3])map[i]=count++;
    const addr=new Int32Array(count),face=new Uint8Array(count);
    const floats=()=>new Float32Array(count);
    const x=floats(),y=floats(),dist=floats().fill(1e6),s=floats(),grain=floats(),bevel=floats();
    for(let i=0;i<map.length;i++){
      const p=map[i];if(p<0)continue;
      addr[p]=i*4;x[p]=(i%n+.5-o)/scale;y[p]=(Math.floor(i/n)+.5-o)/scale;
      grain[p]=(Math.sin(13.717*x[p]+9.331*y[p])*258.172%1)*.6+Math.sin(y[p]*1.7+x[p]*.4)*.4;
    }
    for(let f=0;f<3;f++){
      const cos=Math.cos(f*TAU/3),sin=Math.sin(f*TAU/3);
      const pp=pts.map(p=>({x:cos*p.x-sin*p.y,y:sin*p.x+cos*p.y,d:p.d/pts.at(-1).d}));
      for(let k=1;k<pp.length;k++){
        const a=pp[k-1],b=pp[k],dx=b.x-a.x,dy=b.y-a.y,len2=dx*dx+dy*dy;
        if(!len2)continue;
        const l=Math.max(0,Math.floor((Math.min(a.x,b.x)-radius)*scale+o)-2);
        const t=Math.max(0,Math.floor((Math.min(a.y,b.y)-radius)*scale+o)-2);
        const r=Math.min(n,Math.ceil((Math.max(a.x,b.x)+radius)*scale+o)+2);
        const bottom=Math.min(n,Math.ceil((Math.max(a.y,b.y)+radius)*scale+o)+2);
        for(let row=t;row<bottom;row++)for(let col=l;col<r;col++){
          const i=map[row*n+col];if(i<0)continue;
          const hx=x[i]-a.x,hy=y[i]-a.y,q=clamp((hx*dx+hy*dy)/len2);
          const ax=hx-q*dx,ay=hy-q*dy,d2=ax*ax+ay*ay;
          if(d2>=dist[i])continue;
          dist[i]=d2;
          face[i]=f;s[i]=mix(a.d,b.d,q);
        }
      }
    }
    let lost=0;
    for(let i=0;i<count;i++){
      if(dist[i]===1e6)lost++;
      const h=clamp(Math.sqrt(dist[i])/radius);
      bevel[i]=ease((h-.68)*3.2);
    }
    if(lost)throw new Error("Centreline mismatch");
    return {n,addr,face,s,grain,bevel,mask,count};
  }
  function ramp(stops){
    const rgb=new Uint8Array(3075);let k=0;
    for(let i=0;i<=1024;i++){
      const t=i/1024;
      while(k<stops.length-2&&t>stops[k+1][0])k++;
      const [a,l]=stops[k],[b,r]=stops[k+1],w=clamp((t-a)/(b-a));
      for(let j=0;j<3;j++){
        const m=16-8*j;
        rgb[i*3+j]=Math.round(mix(l>>m&255,r>>m&255,w));
      }
    }
    return rgb
  }
  function ink(out,p,lut,intensity,shade=1,glint=0){
    const k=Math.round(clamp(intensity)*1024)*3;
    out[p]=lut[k]*shade+glint;out[p+1]=lut[k+1]*shade+glint;out[p+2]=lut[k+2]*shade+glint;
  }
  const channels=[
    ramp([[0,0x101a30],[.15,0x142e63],[.4,0x143fc2],[.62,0x115ffe],[.82,0x009bcf],[.95,0x0bd2be],[1,0xa9fff0]]),
    ramp([[0,0xb2bfd7],[.25,0x8196ec],[.55,0x577dff],[.78,0x2bbffb],[.94,0x3df5cf],[1,0xf6fff4]])
  ];
  function frame(g,t,night=0){
    const {addr,face,s,grain,bevel,mask,count}=g,o=mask.data;
    // Measure travel in arc length, so a signal traverses turns at the same speed as straightaways.
   const color=channels[night],head=1-t;
   for(let i=0;i<count;i++){
     const p=addr[i],q=s[i]-head;
     const path=q<0?bell(q/.061):bell(q/.245);
     const hot=bell((q-.012)/.015);
     const depth=.044+.04*(face[i]===0)+.045*Math.cos(4*s[i]-1);
     const value=depth+(.887-depth)*path+.083*hot;
     ink(o,p,color,value,1-.1*bevel[i],.95*grain[i]);
   }
    return mask;
  }
  const png=canvas=>canvas.toDataURL('image/png').split(',')[1];
  const raster=(g,night)=>{
    const c=make('canvas',g.n);
    c.getContext('2d').putImageData(frame(g,1,night),0,0);
    return c;
  };
  function resize(src,n,span=800){
    const c=make('canvas',n),ctx=c.getContext('2d');
    const w=n*800/span,off=(n-w)/2;
    if(span>800){ctx.fillStyle='white';ctx.fillRect(0,0,n,n)}
    ctx.imageSmoothingEnabled=true;ctx.imageSmoothingQuality='high';
    ctx.drawImage(src,off,off,w,w);
    return png(c);
  }
  const output={},g=geometry(128),strip=make('canvas',128),frames=44;
  strip.height=128*frames;
  const ctx=strip.getContext('2d');
  // The endpoint is the actual static logo, never an extra animation loop.
  for(let i=0;i<frames;i++)ctx.putImageData(frame(g,1-(1-i/frames)**1.5),0,i*128);
  output.strip=png(strip);
  const large=geometry(1024);
  for(const night of [0,1]){
    const master=raster(large,night);
    for(const n of [16,20,24,32,48,64,128,256])
      output[night+'-'+n]=n===128?png(raster(g,night)):resize(master,n);
    if(!night)for(const n of [180,192,512])output[n]=resize(master,n,1000);
    if(!night)output.maskable=resize(master,512,1180);
  }
  return output;
}
(async()=>{
  const browser=await chromium.launch({headless:true});
  try{
    const raw=await (await browser.newPage()).evaluate(render,face);
    const take=key=>Buffer.from(raw[key],'base64');
    emit('design/generated/42c-flow.png',take('strip'));
    for(const n of [180,192,512])emit('server/rewire-'+n+'.png',take(n));
    emit('server/rewire-maskable-512.png',take('maskable'));
    for(const night of [0,1]){
      const suffix=night?'-dark':'',images=new Map();
      for(const n of [16,20,24,32,48,64,128,256]){
        const data=take(night+'-'+n);
        images.set(n,data);
        if(n<=48)emit('client/assets/tray'+suffix+'-'+n+'.png',data);
        if(n===128)emit('client/assets/rewire'+suffix+'.png',data);
      }
      emit('client/assets/rewire'+suffix+'.ico',ico(images));
    }
    console.log('42C flow, 44 frames at 128 px, '+take('strip').length+' bytes');
  }finally{await browser.close()}
})().catch(e=>{console.error(e.message.slice(0,300));process.exitCode=1});
