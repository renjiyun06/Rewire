// Do not turn TLS or network errors into a local page during online navigation.
// Even offline, try the LAN before showing a retry link. Never cache chat data.
self.addEventListener("install",event=>event.waitUntil(self.skipWaiting()));
self.addEventListener("activate",event=>event.waitUntil(self.clients.claim()));
self.addEventListener("fetch",event=>{
  const req=event.request;
  if(req.method!=="GET"||req.mode!=="navigate")return;
  const url=new URL(req.url);
  if(url.origin!==self.location.origin||url.pathname!=="/"||url.search)return;
  // Leave retries and online (or unknown) connectivity to the browser.
  if(self.navigator.onLine!==false)return;
  event.respondWith(fetch(req).catch(()=>new Response(`<!doctype html>
<html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#FFFFFF"><title>Rewire · 等待连接</title>
<style>body{display:grid;min-height:90vh;place-content:center;text-align:center;font:14px/1.6 system-ui;color:#191919}h1{font-size:18px;font-weight:500;margin:0}p{color:#595959}a{background:#191919;border-radius:10px;color:white;text-decoration:none;padding:10px 16px;justify-self:center}</style>
<h1>暂时无法连接 Rewire</h1><p>请检查局域网连接，再点下方按钮重试。<br>如果浏览器提示证书错误，请先停止访问。</p><a href="/?reconnect=1">重新连接</a></html>`,
    {status:503,headers:{"Content-Type":"text/html; charset=utf-8","Cache-Control":"no-store","Content-Security-Policy":"default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'"}})));
});
