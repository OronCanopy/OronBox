import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_bridge.dart';

void main() {
  test('H5 configuration receives this browser hardware type', () async {
    final bootstrap = OPlusAccountWebBridge.bootstrap({
      'https://muc.heytap.com',
    });
    final script =
        '''
const vm = require('node:vm');
const assert = require('node:assert/strict');
(async () => {
 for (const [agent, expected] of [
  ['Mozilla/5.0 (Linux; Android 16) Mobile Safari/537.36', 'Mobile'],
  ['Mozilla/5.0 (Linux; Android 16) Safari/537.36', 'pad'],
  ['Mozilla/5.0 (iPhone; CPU iPhone OS 18) Mobile Safari/605.1.15', 'Mobile'],
  ['Mozilla/5.0 (iPad; CPU OS 18) Mobile Safari/605.1.15', 'pad'],
  ['Mozilla/5.0 (Windows NT 10.0) Chrome/150', 'pc'],
 ]) {
  const replies = [];
  const context = {
   location: {origin:'https://muc.heytap.com'}, navigator:{userAgent:agent},
   prompt(){throw Error('Unexpected fallback')},
   webviewAll:{callHandler:async()=>({code:0,data:{'X-Biz-AppId':'fixture'}})},
   HeytapJsApi:{callback:(id,result)=>replies.push(result)},
  };
  context.top=context; context.globalThis=context;
  vm.runInNewContext(${jsonEncode(bootstrap)},context);
  assert.equal(context.HeytapNativeApi.invoke('account.getClientHeader','{}',1),true);
  await new Promise(resolve=>setImmediate(resolve));
  assert.equal(replies[0].data['X-Device-HardwareType'],expected);
 }
})().catch(error=>{console.error(error);process.exitCode=1});
''';
    final directory = await Directory.systemTemp.createTemp('oplus-hardware-');
    try {
      final file = File('${directory.path}/replay.cjs');
      await file.writeAsString(script);
      final result = await Process.run('node', [file.path]);
      expect(result.exitCode, 0, reason: result.stderr.toString());
    } finally {
      await directory.delete(recursive: true);
    }
  });

  test('official bridge acknowledgement prevents prompt fallback and dispatches once', () async {
    final bootstrap = OPlusAccountWebBridge.bootstrap({
      'https://muc.heytap.com',
    });
    final script =
        '''
const vm = require('node:vm');
const assert = require('node:assert/strict');
const calls = [], replies = [], prompts = [];
const context = {
 location: {origin: 'https://muc.heytap.com'},
 prompt: (...args) => {prompts.push(args); return 'ordinary';},
 webviewAll: {callHandler: async (...args) => {calls.push(args); return {code:0,data:{ok:true}};}},
 HeytapJsApi: {callback: (...args) => replies.push(args)}
};
context.top = context; context.globalThis = context;
vm.runInNewContext(${jsonEncode(bootstrap)}, context);
const accepted = context.HeytapNativeApi.invoke('account.getClientHeader', '{}', 1);
if (!accepted) context.prompt('webBridge:{"method":"account.getClientHeader","arguments":"{}","callbackId":1}', 'webBridge:');
setImmediate(() => {
 assert.equal(accepted, true);
 assert.equal(calls.length, 1);
 assert.equal(prompts.length, 0);
 assert.equal(replies.length, 1);
 assert.equal(replies[0][0], 1);
 context.prompt('webBridge:{"method":"account.get_duid","arguments":"{}","callbackId":2}', 'webBridge:');
 setImmediate(() => {
  assert.equal(calls.length, 2);
  assert.equal(replies[1][0], 2);
  assert.equal(context.prompt('ordinary', ''), 'ordinary');
  context.location.origin = 'https://untrusted.test';
  context.prompt('webBridge:{}', '');
  assert.equal(calls.length, 2);
  assert.equal(prompts.length, 2);
 });
});
''';
    final directory = await Directory.systemTemp.createTemp('oplus-bootstrap-');
    try {
      final file = File('${directory.path}/replay.cjs');
      await file.writeAsString(script);
      final result = await Process.run('node', [file.path]);
      expect(result.exitCode, 0, reason: result.stderr.toString());
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
