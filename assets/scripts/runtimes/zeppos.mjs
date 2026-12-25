import * as std from 'qjs:std';
import * as os from 'qjs:os';
const send = value => { std.out.puts(JSON.stringify(value) + '\n'); std.out.flush(); };
const pending = new Map();
let nextHost = 0;
for (const level of ['log', 'info', 'warn', 'error', 'debug']) {
  console[level] = (...values) => std.err.puts(values.map(String).join(' ') + '\n');
}
globalThis.sendMessage = (channel, text) => {
  if (channel !== 'OronBoxHost') return;
  const message = JSON.parse(text);
  const id = String(++nextHost);
  return new Promise((resolve, reject) => {
    pending.set(id, {resolve, reject, requestId: message.requestId});
    send({type: 'host', id, method: message.method, args: message.args || []});
  });
};
globalThis.setTimeout = (callback, delay = 0, ...args) => os.setTimeout(() => callback(...args), delay);
globalThis.clearTimeout = id => os.clearTimeout(id);
globalThis.setInterval = (callback, delay = 0, ...args) => os.setInterval(() => callback(...args), delay);
globalThis.clearInterval = id => os.clearInterval(id);
let command;
while ((command = std.in.getline()) !== null) {
  const message = JSON.parse(command);
  if (message.type === 'host-result') {
    const request = pending.get(message.id);
    if (request) {
      pending.delete(message.id);
      if (request.requestId && typeof globalThis.__obSettleHostRequest === 'function') {
        globalThis.__obSettleHostRequest(request.requestId, message.ok, message.payload);
      }
      if (message.ok) request.resolve(message.payload);
      else request.reject(new Error(message.error));
    }
  } else if (message.type === 'eval') {
    const id = message.id;
    Promise.resolve().then(() => (0, eval)(message.source)).then(
      payload => send({type:'reply', id, ok:true, payload:payload ?? null}),
      error => send({type:'reply', id, ok:false, error:String(error) + '\n' + (error.stack || '')}),
    );
  }
  // Yield to jobs and timers before reading another input frame. A host-side
  // heartbeat keeps idle timer callbacks observable without blocking the UI.
  await os.sleepAsync(0);
}
