// Generate a single, local review artifact using the shared grayscale design kit.
// The shipping web client, native app and everyday design demo stay untouched.
import {readFileSync,writeFileSync} from 'node:fs';
const read = p=>readFileSync(new URL(p,import.meta.url),'utf8').replaceAll('\r\n','\n');
const kit = p=>read('../../design/'+p);
const mark='data:image/png;base64,'+readFileSync(new URL('../../design/preview/mark.png',import.meta.url)).toString('base64');
const logo='data:image/svg+xml;base64,'+Buffer.from(kit('generated/rewire.svg')).toString('base64');
function between(text, start, end) {
  const i=text.indexOf(start), j=end ? text.indexOf(end,i+start.length):text.length;
  if (i<0 || j<=i) throw Error('Check the design kit near '+start);
  return text.slice(i,j);
}
const html=kit('index.html'), app=kit('preview/app.js');
const shell=between(html,'<main id="demo"','<main id="compare"')
  .replace('<div id="compose"','<div id="live-activity" hidden></div>\n    <div id="compose"');
const base=[
  between(app,'const $ =','function reset()'),
  between(app,'function same()', 'function draw()'),
  between(app,"$('draft').oninput=", "$('send').onclick="),
  between(app,'function valid(', "$('scenario').onchange="),
  between(app,"$('show-rail').onclick=", 'for(const b of document.querySelectorAll'),
  between(app,'const defaults =', '\nreset();')
].join('\n');
const page=[
  '<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">',
  '<title>Rewire · 本机会话活动预览</title><link rel="icon" href="preview/mark.png">',
  '<style>',kit('generated/rewire.css'),kit('preview/review.css'),read('activity.css'),'</style></head><body>',
  between(html,'<svg class="symbols"','<header id="review">'),read('controls.html'),shell,
  between(html,'<div id="tip"', '</body>'),
  '<script>\n"use strict";',base,read('activity.js'),'</script></body></html>'
].join('\n').replaceAll('preview/mark.png',mark).replaceAll('generated/rewire.svg',logo);
if(/\b(?:href|src)="(?!data:|#)/.test(page)) throw Error('Unexpected dependency');
const output = '../../Rewire-Activity-Preview.html';
if(process.argv.includes('--check')){
  if(read(output)!==page)throw Error('Run node design/build-previews.mjs');
}else writeFileSync(new URL(output,import.meta.url),page);
console.log('Rewire-Activity-Preview.html',Buffer.byteLength(page));
