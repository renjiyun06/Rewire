import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
import {compile} from './sync.mjs';
const doc=JSON.parse(readFileSync(new URL('./rewire.tokens.json',import.meta.url),'utf8'));
const {tokens,css,rs}=compile(doc);
const v=k=>tokens.get(k).value;
assert.throws(()=>compile({bad:{$type:'color',$value:{
  colorSpace:'srgb',components:[0,0,1],hex:'#'+'0000FF'
}}}),/grayscale/);
assert.equal(v('brand.ink').hex,v('color.primary').hex);
const mark=readFileSync(new URL('./generated/rewire.svg',import.meta.url),'utf8');
assert.deepEqual([...mark.matchAll(/\bfill="([^"]+)"/g)].map(m=>m[1]),Array(2).fill(v('brand.ink').hex));
const relative=key=>v('color.'+key).components.reduce((l,c,i)=>l+[.2126,.7152,.0722][i]*(c<=.04045?c/12.92:((c+.055)/1.055)**2.4),0);
let ratios=[];
for(const fg of ['primary','secondary','quiet','inverse','error','focus','reading','active','bolt']){
  for(const bg of fg==='inverse'?['action','action-hover','error','error-hover']:fg==='active'||fg==='bolt'?['canvas','active-bg','hover']:fg==='error'?['error-bg','canvas']:['canvas','rail','hover','subtle','selected']){
    const a=relative(fg),b=relative(bg);
    const ratio=(Math.max(a,b)+.05)/(Math.min(a,b)+.05);
    assert(ratio>=(fg==='focus'?3:4.5),fg+' on '+bg+' '+ratio);
    ratios.push(ratio);
  }
}
for (const role of Object.keys(doc.type)){
  assert(v('leading.'+role).value>=v('type.'+role).value*1.3,role);
}
assert(v('type.note').value>=12 && v('control.small').value>=28);
assert(v('chat.composer-min').value >= v('control.normal').value+2*v('chat.composer-pad-y').value);
assert.equal(v('chat.caption-inset').value+v('control.small').value/2, v('chat.nav-inset').value+v('space.sm').value+v('space.xxl').value/2);
assert(v('chat.composer-max').value >= v('chat.composer-min').value);
assert(v('chat.pair-gap').value < v('chat.turn-gap').value);
assert(v('chat.nav-height').value>=32 && v('chat.composer-min').value>=v('control.large').value);
for (const role of Object.keys(doc.weight)){
  const weight=v('weight.'+role);
  assert([400,500].includes(weight), 'No simulated bold in '+role);
}
assert.equal(v('weight.body'),400);
assert.equal(v('type.menu').value,v('type.ui').value);
assert(v('chat.caption-inset').value+v('control.small').value+v('menu.inset').value+3*v('menu.width').value <= v('chat.sidebar').value);
assert(v('menu.row').value>=v('control.small').value);
const alias=t=>({$value:'{'+t+'}'});
for(const [bad,pattern] of [[{a:alias('a')},/Circular/],[{a:alias('z')},/Missing/],
  [{a:doc.type.body,b:{$type:'color',...alias('a')}},/mismatch/],
  [{a:{b:doc.type.body},'a-b':doc.type.body},/collision/]]) assert.throws(()=>compile(bad),pattern);
assert(css.includes('--rw-chat-user-fill: var(--rw-color-subtle)'));
assert(rs.includes('CHAT_USER_FILL: &str = COLOR_SUBTLE'));
console.log(ratios.length+' color pairs, minimum '+Math.min(...ratios).toFixed(2)+':1. Dimensions, aliases and output guards passed.');
