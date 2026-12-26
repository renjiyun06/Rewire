// Package the live design kit and activity demo for review without a web server.
import {readFileSync, writeFileSync} from 'node:fs';
import {basename} from 'node:path';
import '../prototypes/local-activity/build.mjs';

const read = name => readFileSync(new URL(name, import.meta.url));
const text = name => read(name).toString('utf8').replaceAll('\r\n','\n');
const data = (name,type) => 'data:' + type + ';base64,' + read(name).toString('base64');
let html = text('index.html')
  .replace(/<link rel="stylesheet" href="([^"]+)">/g, (_,src)=>'<style>\n'+text(src)+'\n</style>')
  .replace('<script defer src="preview/app.js"></script>', '')
  .replace('</body>', ()=>'<script>\n'+text('preview/app.js')+'\n</script></body>')
  .replace(/<a href="([^"]+)" download>/g, (_,src)=>
    '<a href="'+data(src,'application/octet-stream')+'" download="'+basename(src)+'">');
for(const name of ['preview/mark.png','preview/current.png','preview/proposed.png','generated/rewire.svg']){
  html=html.replaceAll(name,data(name,name.endsWith('.png')?'image/png':'image/svg+xml'));
}
if (/\b(?:href|src)="(?!data:|#|https:)/.test(html)) throw Error('Unexpected local dependency');
const output = new URL('../Rewire-Design-Preview.html',import.meta.url);
if(process.argv.includes('--check')){
  if(text(output)!==html)throw Error('Run node design/build-previews.mjs');
}else writeFileSync(output,html);
console.log('Rewire-Design-Preview.html',Buffer.byteLength(html));
