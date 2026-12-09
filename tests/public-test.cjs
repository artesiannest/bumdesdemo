const {JSDOM}=require('jsdom'),vm=require('vm'),fs=require('fs'),assert=require('node:assert/strict');
const dom=new JSDOM('<div id="app"></div><dialog id="modal"></dialog><div id="toast"></div>',{url:'https://bumdes.test/',runScripts:'outside-only'}),w=dom.window,ctx=dom.getInternalVMContext();
w.BUMDES_CONFIG={mode:'supabase'};let requests=0;w.fetch=()=>{requests++;throw Error('Public pages must not request private data')};w.scrollTo=()=>{};w.HTMLElement.prototype.scrollIntoView=()=>{};w.HTMLDialogElement.prototype.showModal=function(){this.open=true};w.HTMLDialogElement.prototype.close=function(){this.open=false};
for(const f of ['engine.js','public-content.js','public.js','app.js'])vm.runInContext(fs.readFileSync(f,'utf8'),ctx);
const run=s=>vm.runInContext(s,ctx),click=s=>w.document.querySelector(s).click(),next=()=>new Promise(r=>setImmediate(r));
(async()=>{
 assert(w.document.querySelector('.public-site'));assert.equal(requests,0);assert(!w.document.querySelector('#login-form'));
 for(const page of ['profil','marketplace','wisata','layanan','berita','beranda']){w.location.hash=page;w.dispatchEvent(new w.HashChangeEvent('hashchange'));assert(w.document.querySelector('#pub-main h1'));assert(!w.document.querySelector('#app').innerHTML.includes('undefined'));assert.equal(requests,0)}
 w.location.hash='marketplace';w.dispatchEvent(new w.HashChangeEvent('hashchange'));assert.equal(w.document.querySelectorAll('.pub-product').length,9);
 let input=w.document.querySelector('#pub-search');input.value='Kopi';input.dispatchEvent(new w.Event('input',{bubbles:true}));assert.equal(w.document.querySelectorAll('.pub-product').length,2);
 click('[data-public="product"]');assert(w.document.querySelector('#modal').open);assert(w.document.querySelector('#modal').textContent.includes('Kopi'));
 click('[data-public="order"]');assert(w.document.querySelector('#modal').textContent.includes('belum diatur'));assert(!w.document.querySelector('#modal a[href^="https://wa.me"]'));
 w.BUMDES_PUBLIC.whatsapp='6281234567890';click('[data-public="close"]');click('[data-public="order"]');assert(w.document.querySelector('#modal a[href^="https://wa.me/6281234567890"]'));
 w.location.hash='layanan';w.dispatchEvent(new w.HashChangeEvent('hashchange'));click('[data-public="track"]');assert(w.document.querySelector('#pub-track-result').textContent.includes('terlebih dahulu'));w.document.querySelector('#pub-track').value='REF-001';click('[data-public="track"]');assert(w.document.querySelector('#pub-track-result').textContent.includes('belum terhubung'));
 w.location.hash='berita';w.dispatchEvent(new w.HashChangeEvent('hashchange'));click('[data-public="article"]');assert(w.document.querySelector('#modal').textContent.includes('Artikel contoh'));click('[data-public="close"]');
 w.location.hash='admin';w.dispatchEvent(new w.HashChangeEvent('hashchange'));await next();assert(w.document.querySelector('#login-form'));click('[data-action="password"]');assert.equal(w.document.querySelector('#password').type,'text');click('[data-action="demo"]');await next();assert(w.document.querySelector('.sidebar'));
 w.location.hash='beranda';w.dispatchEvent(new w.HashChangeEvent('hashchange'));assert(w.document.querySelector('.public-site'));assert.equal(run('user'),null);assert.equal(requests,0);
 console.log('PASS six public pages, no private API calls, search, detail dialogs, contact setup, service tracking honesty, news, admin login, demo, return to public');w.close();
})().catch(e=>{console.error(e);w.close();process.exitCode=1});
