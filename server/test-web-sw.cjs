// Run with node test-web-sw.cjs. No browser state or live API traffic.
const assert=require("node:assert/strict");
const fs=require("node:fs"), path=require("node:path"), vm=require("node:vm");
const test=require("node:test");
const source=fs.readFileSync(path.join(__dirname,"sw.js"),"utf8");
const origin="https://rewire.test:47664";

function navigate(onLine, url="/", options={}, network){
  const handlers={};
  const self={location:{origin},navigator:{onLine},
    addEventListener:(name,fn)=>{handlers[name]=fn}};
  const request={method:"GET",mode:"navigate",url:new URL(url,origin).href,...options};
  let response,requests=0;
  const fetch=req=>{
    requests++;
    assert.equal(req,request);
    return network ? Promise.resolve(network) : Promise.reject(new TypeError("Load failed"));
  };
  vm.runInNewContext(source,{self,fetch,URL,Response});
  handlers.fetch({request,respondWith(promise){response=promise}});
  return {response,requests};
}

test("let the browser handle online and unknown connectivity, including TLS errors",()=>{
  for(const online of [true,undefined]){
    assert.deepEqual(navigate(online),{response:undefined,requests:0});
  }
});
test("offline fallback offers a direct retry even when still reported offline",async()=>{
  const {response,requests}=navigate(false);
  assert.equal(requests,1);
  const page=await response;
  assert.equal(page.status,503);
  assert.equal(page.headers.get("Cache-Control"),"no-store");
  const retry=(await page.text()).match(/<a href="([^"]+)"/)[1];
  assert.equal(retry,"/?reconnect=1");
  assert.deepEqual(navigate(false,retry),{response:undefined,requests:0});
});
test("try the LAN even without internet and preserve HTTP responses",async()=>{
  for(const status of [200,403,503]){
    const remote=new Response("server",{status});
    assert.equal(await navigate(false,"/",{},remote).response,remote);
  }
});
test("do not handle diagnostics, assets, APIs, other origins or non-navigation requests",()=>{
  for(const [url,options] of [["/?rewire-icon-check=1"],["/rewire-180.png"],["/node/sessions"],
      ["https://other.test/"],["/",{method:"POST"}],["/",{mode:"cors"}]]){
    assert.deepEqual(navigate(false,url,options),{response:undefined,requests:0});
  }
});
