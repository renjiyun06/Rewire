// Node 22+. No package install. Supports the DTCG subset documented in README.md.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';
import assert from 'node:assert/strict';

const source = new URL('./rewire.tokens.json', import.meta.url);
const name = key => key.replaceAll('.', '-');
const rust = key => name(key).toUpperCase().replaceAll('-', '_');

function literal(type, value, key) {
  switch (type) {
    case 'color': {
      const {colorSpace, components, hex, alpha = 1} = value;
      assert(colorSpace === 'srgb' && alpha === 1 && components.length === 3
        && components.every(n => Number.isFinite(n) && n >= 0 && n <= 1), key);
      assert(components.every(n => n === components[0]), 'Rewire requires neutral grayscale: '+key);
      const rgb = components.map(n => Math.round(n*255).toString(16).padStart(2,'0')).join('');
      assert.equal(hex.toLowerCase(), '#'+rgb, key);
      return [hex, '&str', JSON.stringify(hex)];
    }
    case 'dimension':
      assert(value.unit === 'px' && Number.isSafeInteger(value.value) && value.value >= 0, key);
      return [value.value+'px', 'f32', value.value+'.0'];
    case 'fontWeight':
      assert(Number.isInteger(value) && value > 0 && value <= 1000, key);
      return [String(value), 'f32', value+'.0'];
    case 'fontFamily':
      assert(Array.isArray(value) && value.length && value.every(s => /^[\w .-]+$/.test(s)), key);
      return [value.map(x => JSON.stringify(x)).join(', ')+(key==='font.mono'?', monospace':', sans-serif'),
        '&str', JSON.stringify(value.join(', '))];
    default: throw Error('Unsupported type at '+key);
  }
}

export function compile(root) {
  const leaves = new Map(), identifiers = new Set(), cache = new Map(), stack = new Set();
  function collect(group, prefix='') {
    for (const [part, v] of Object.entries(group)) {
      if (part === '$description') continue;
      const key = prefix+part;
      assert(/^[a-z][a-z0-9-]*$/.test(part) && v && typeof v === 'object',key);
      if (!Object.hasOwn(v,'$value')) { collect(v,key+'.'); continue; }
      assert(!identifiers.has(rust(key)), 'Name collision at '+key);
      identifiers.add(rust(key)); leaves.set(key,v);
    }
  }
  collect(root);
  function expand(key) {
    if (cache.has(key)) return cache.get(key);
    assert(!stack.has(key),'Circular alias at '+key);
    assert(leaves.has(key),'Missing token '+key);
    stack.add(key);
    const { $value:v, $type:type }=leaves.get(key);
    const alias = typeof v === 'string' && /^\{([^{}]+)\}$/.exec(v);
    let row;
    if (alias) {
      const target = expand(alias[1]);
      assert(!type || type === target.type,'Type mismatch at '+key);
      row = {...target, css:'var(--rw-'+name(alias[1])+')', rs:rust(alias[1])};
    } else {
      const [css,rt,rs] = literal(type,v,key);
      row = {type,css,rt,rs,value:v};
    }
    stack.delete(key); cache.set(key,row);
    return row;
  }
  const note='Generated from rewire.tokens.json by sync.mjs. Edit the source only.';
  const css=['/* '+note+' */',':root {'], rs=['// '+note,'#[allow(dead_code)]','pub mod rw {'];
  for (const k of leaves.keys()) {
    const {css:c,rt,rs:r}=expand(k);
    css.push('  --rw-'+name(k)+': '+c+';');
    rs.push('    pub const '+rust(k)+': '+rt+' = '+r+';');
  }
  return {css:css.join('\n')+'\n}\n',rs:rs.join('\n')+'\n}\n',tokens:cache};
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const built=compile(JSON.parse(readFileSync(source,'utf8')));
  // One pair of paths for the native mark and the browser. Letters and dot share one ink.
  const paths=readFileSync(new URL('./wordmark.path', source),'utf8').trim()
    .split(/\r?\n\r?\n/).map(d=>d.replace(/\s+/g,' '));
  assert(paths.length===2 && paths.every(d=>/^M[MHVZCL0-9. ]+Z$/.test(d)), 'Wordmark geometry');
  const [letters,dot]=paths, value=k=>built.tokens.get('brand.'+k).value;
  const w=value('width').value,h=value('height').value;
  assert(w===61 && h===18, 'Wordmark paths use a 61 × 18 view box');
  built.rs += 'pub const WORDMARK: &str = '+JSON.stringify(letters)+';\n'
    +'pub const WORDMARK_DOT: &str = '+JSON.stringify(dot)+';\n';
  built.svg = '<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'">\n'
    +'  <path fill="'+value('ink').hex+'" fill-rule="evenodd" d="'+letters+'"/>\n'
    +'  <path fill="'+value('ink').hex+'" d="'+dot+'"/>\n</svg>\n';
  const check=process.argv.includes('--check');
  if (!check) mkdirSync(new URL('./generated/',source),{recursive:true});
  for (const ext of ['css','rs','svg']) {
    const url=new URL('./generated/rewire.'+ext,source);
    if (check) assert(readFileSync(url,'utf8').replaceAll('\r\n','\n')===built[ext], 'Stale output '+url);
    else writeFileSync(url,built[ext]);
  }
  console.log(built.tokens.size+' tokens, CSS + Rust + SVG '+(check?'verified':'generated'));
}
