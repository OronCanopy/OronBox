import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import vm from 'node:vm';
import { webcrypto } from 'node:crypto';
import { test } from 'node:test';

test('browser bundle retains codec execution and memory access without a JS interpreter', async () => {
  const context = {WebAssembly, Uint8Array, DataView, crypto:webcrypto};
  vm.runInNewContext(await readFile('web/oronbox_plugin_runtime.js','utf8'),context);
  assert.equal(context.OronBoxPluginRuntime.create, undefined);
  const codec = await context.OronBoxPluginRuntime.instantiateCore(await readFile('assets/wasm/opus_frame_decoder.wasm'),true);
  const [mapping] = codec.call('opus_alloc',[1]);
  const [pcm] = codec.call('opus_alloc',[5760*4]);
  codec.write('memory',mapping,new Uint8Array([0]));
  const [decoder] = codec.call('opus_decoder_create',[48000,1,1,0,mapping,0,0]);
  assert.ok(decoder>0);
  try {
    const [samples] = codec.call('opus_decode_float',[decoder,0,0,pcm]);
    assert.ok(samples>0 && samples<=5760);
    assert.equal(codec.read('memory',pcm,samples*4).length,samples*4);
  } finally {
    codec.call('opus_decoder_destroy',[decoder]);
    codec.call('opus_free',[mapping]);
    codec.call('opus_free',[pcm]);
  }
});
