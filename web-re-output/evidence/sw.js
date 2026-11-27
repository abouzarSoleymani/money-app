/* RizKharj — service worker: app shell offline, fonts cached after first online load */
var VERSION='1.26.0-7c17a0062c';
var CACHE='rizkharj-'+VERSION, FONTS='dakhl-fonts';
var SHELL=new URL('./',self.location.href).href, SHELL_INDEX=new URL('./index.html',self.location.href).href;
var CORE=['./manifest.json','./icon-180.png','./icon-192.png','./icon-512.png','./icon-512-maskable.png'];
function clean(r){ return new Response(r.body,{status:r.status,statusText:r.statusText,headers:r.headers}); }
function isShell(u){ var p=new URL(u,self.location.href).href; return p===SHELL||p===SHELL_INDEX; }
self.addEventListener('install',function(e){ e.waitUntil(caches.open(CACHE).then(function(c){
  return Promise.all([c.addAll(CORE), fetch('./',{cache:'no-cache'}).then(function(r){ if(r.ok) return c.put(SHELL,clean(r)); }), fetch('./index.html',{cache:'no-cache'}).then(function(r){ if(r.ok) return c.put(SHELL_INDEX,clean(r)); }).catch(function(){})]);
}).then(function(){ return self.skipWaiting(); })); });
self.addEventListener('activate',function(e){ e.waitUntil(caches.keys().then(function(keys){ return Promise.all(keys.filter(function(k){ return (k.indexOf('dakhl-')===0 || k.indexOf('rizkharj-')===0) && k!==CACHE && k!==FONTS; }).map(function(k){ return caches.delete(k); })); }).then(function(){ return self.clients.claim(); })); });
self.addEventListener('fetch',function(e){ var req=e.request; if(req.method!=='GET') return; var url=new URL(req.url);
  if(req.mode==='navigate'){ e.respondWith(fetch(req).then(function(r){ if(r&&r.ok&&isShell(req.url)&&(r.headers.get('content-type')||'').indexOf('text/html')>=0){ var copy=clean(r.clone()); caches.open(CACHE).then(function(c){ c.put(SHELL,copy); }); } return r; }).catch(function(){ return caches.match(SHELL).then(function(hit){ return hit||caches.match(SHELL_INDEX); }).then(function(hit){ return hit||Response.error(); }); })); return; }
  if(url.origin===self.location.origin){ e.respondWith(caches.match(req).then(function(hit){ return hit||fetch(req).then(function(r){ if(r&&r.ok){ var copy=r.clone(); caches.open(CACHE).then(function(c){ c.put(req,copy); }); } return r; }); })); return; }
  if(url.hostname==='fonts.googleapis.com'||url.hostname==='fonts.gstatic.com'){ e.respondWith(caches.open(FONTS).then(function(c){ return c.match(req).then(function(hit){ var net=fetch(req).then(function(r){ if(r&&(r.ok||r.type==='opaque')) c.put(req,r.clone()); return r; }).catch(function(){ return null; }); return hit||net.then(function(r){ return r||Response.error(); }); }); })); return; }
});
