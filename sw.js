const C="replog-v47",SHELL=["./","./index.html","./manifest.webmanifest","./icon-192.png","./icon-512.png","./badge-96.png"];
self.addEventListener("install",e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(SHELL)));self.skipWaiting()});
self.addEventListener("activate",e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==C).map(k=>caches.delete(k)))));self.clients.claim()});
self.addEventListener("fetch",e=>{const u=new URL(e.request.url);if(e.request.method!=="GET"||u.origin!==location.origin)return;
  e.respondWith(fetch(e.request,{cache:"no-cache"}).then(r=>{const cp=r.clone();caches.open(C).then(c=>c.put(e.request,cp));return r}).catch(()=>caches.match(e.request).then(m=>m||caches.match("./index.html"))))});
self.addEventListener("push",e=>{let d={};try{d=e.data.json()}catch(x){d={title:"RepLog",body:e.data?e.data.text():""}}
  e.waitUntil(self.registration.showNotification(d.title||"RepLog",{body:d.body||"",tag:d.tag||"replog",renotify:true,icon:"icon-192.png",badge:d.badge||"badge-96.png",vibrate:[200,100,200],data:{url:/^\.\/(\?[\w=&-]*)?$/.test(d.url||"")?d.url:"./"}}))});
self.addEventListener("notificationclick",e=>{e.notification.close();const u=e.notification.data?.url||"./";e.waitUntil(clients.matchAll({type:"window",includeUncontrolled:true}).then(cs=>{for(const c of cs){if("navigate" in c&&u!=="./")return c.navigate(u).then(w=>(w||c).focus()).catch(()=>c.focus());if("focus" in c)return c.focus()}return clients.openWindow(u)}))});
