import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import vm from 'node:vm';
import { MessageChannel } from 'node:worker_threads';
import { webcrypto } from 'node:crypto';
import { test } from 'node:test';

// The optional SDK path exercises the actual upstream client without vendoring it.
const sdk = process.env.ORONBOX_ASTROBOX_WEB_SDK;
test('Web host transfers a session port and supports official requests, events and navigation', async () => {
  let iframe;
  const parent = new EventTarget();
  const child = Object.assign(new EventTarget(), { crypto:webcrypto });
  child.document = {documentElement:{style:{setProperty(){}}}};
  child.parent = parent;
  parent.postMessage = data => queueMicrotask(() => parent.dispatchEvent(Object.assign(new Event('message'), {source:child,data})));
  child.postMessage = (data, _, ports) => child.dispatchEvent(Object.assign(new Event('message'), {source:parent,data,ports}));
  const received = [];
  const context = {
    window:parent, MessageChannel,
    document:{ createElement:() => iframe = {contentWindow:child, style:{}, setAttribute(){}, remove(){}}, body:{append(){}} },
    OronBoxPluginWeb:{postMessage(raw) {
      const message = JSON.parse(raw); received.push(message);
      if (message.type === 'request') {
        parent.__obPluginMessage({type:'response', id:message.id, ok:true, payload:message.payload});
      }
    }},
  };
  vm.runInNewContext(await readFile('assets/scripts/runtimes/web-host.js','utf8'), context);
  parent.__obPluginStart({session:'fixture', html:'<main>Plugin</main>', insets:{top:0,right:0,bottom:20,left:0}});
  assert.match(iframe.srcdoc, /<\/script><main>Plugin<\/main>$/);
  vm.runInNewContext(iframe.srcdoc.match(/<script>(.*?)<\/script>/s)[1], {window:child, document:child.document});
  assert.equal(child.__ASTROBOX_WEB_NAVIGATION__, true);
  if (sdk) {
    const {connectAstroboxWeb} = await import(sdk);
    globalThis.window = child;
    const client = connectAstroboxWeb({timeoutMs:2000});
    delete globalThis.window;
    try {
      await client.ready;
      assert.deepEqual(await client.request('demo.echo',{value:7}), {value:7});
      const emitted = new Promise(resolve => client.on('fixture.event', resolve));
      parent.__obPluginMessage({type:'event',topic:'fixture.event',payload:'false'});
      assert.equal(await emitted, false);
      const safeArea = new Promise(resolve => client.onSafeAreaChange(resolve));
      parent.__obPluginMessage({type:'safe-area',insets:{top:0,right:0,bottom:30,left:0}});
      assert.equal((await safeArea).bottom,30);
      let back = 0;
      const router = {getSnapshot:()=>({current:{title:'Detail'},canGoBack:true}),subscribe:()=>()=>{},navigateBack:()=>{++back;}};
      client.bindNavigation(router);
      await new Promise(resolve=>setTimeout(resolve,20));
      assert.equal(received.at(-1).title,'Detail');
      parent.__obPluginMessage({type:'navigate-back'});
      await new Promise(resolve=>setTimeout(resolve,20));
      assert.equal(back,1);
    } finally { client.close(); }
  } else {
    // Always check port transfer and correlation even without an upstream checkout.
    let port;
    const completed = new Promise(resolve => child.addEventListener('message', event => {
      port=event.ports[0];
      port.onmessage=({data})=>{
        if (data.type==='ready') port.postMessage({astroboxWeb:5,session:'fixture',type:'request',id:'1',method:'demo.echo',payload:'false'});
        if (data.type==='response') { assert.equal(data.payload,'false'); resolve(); }
      };
      port.postMessage({astroboxWeb:5,session:'fixture',type:'connected'});
    },{once:true}));
    parent.postMessage({astroboxWeb:5,session:'fixture',type:'ready'});
    await completed; port.close();
  }
  parent.dispatchEvent(new Event('pagehide'));
});
