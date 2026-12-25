(() => {
  let frame, port, session;
  const wire = message => ({astroboxWeb: 5, session, ...message});
  const native = message => OronBoxPluginWeb.postMessage(JSON.stringify(message));
  const send = message => port?.postMessage(wire(message));
  const dispose = () => { port?.close(); port = undefined; frame?.remove(); };
  window.addEventListener('pagehide', dispose);
  window.addEventListener('message', event => {
    if (!frame || event.source !== frame.contentWindow || event.data?.astroboxWeb !== 5 ||
        event.data.session !== session || event.data.type !== 'ready') return;
    if (port) return;
    const channel = new MessageChannel();
    port = channel.port1;
    port.onmessage = event => {
      const message = event.data;
      if (message?.astroboxWeb !== 5 || message.session !== session) return;
      if (message.type === 'connected') send({type: 'ready'});
      else if (message.type === 'request' || message.type === 'navigation-state') native(message);
    };
    port.start();
    frame.contentWindow.postMessage({astroboxWeb:5, type:'connect'}, '*', [channel.port2]);
  });
  window.__obPluginStart = options => {
    dispose();
    session = options.session;
    frame = document.createElement('iframe');
    frame.setAttribute('sandbox', 'allow-scripts');
    frame.style.cssText = 'border:0;width:100%;height:100%;display:block';
    const setup = 'window.__ASTROBOX_WEB_SESSION__=' + JSON.stringify(session) +
      ';window.__ASTROBOX_WEB_NAVIGATION__=true;window.__ASTROBOX_WEB_SAFE_AREA__=' + JSON.stringify(options.insets) +
      ';Object.entries(window.__ASTROBOX_WEB_SAFE_AREA__).forEach(([side,value])=>document.documentElement.style.setProperty("--astrobox-safe-area-"+side,value+"px"));';
    frame.srcdoc = '<meta name="viewport" content="width=device-width,initial-scale=1">' +
      '<meta http-equiv="Content-Security-Policy" content="default-src \'none\'; script-src \'unsafe-inline\'; style-src \'unsafe-inline\'; img-src data:; font-src data:; media-src data:">' +
      '<script>' + setup + '<\/script>' + options.html;
    document.body.append(frame);
  };
  window.__obPluginMessage = send;
})();
