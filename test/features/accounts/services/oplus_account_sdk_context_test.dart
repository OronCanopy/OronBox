import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_bridge.dart';

void main() {
  test('Chinese script tags select a supported H5 language and retain system locale', () {
    for (final entry in {
      'zh-Hans-SG': 'zh-CN',
      'zh-SG': 'zh-CN',
      'zh_Hans_CN': 'zh-CN',
      'zh-Hant-HK': 'zh-TW',
      'zh-TW': 'zh-TW',
      'en-US': 'en-US',
      'ja-JP': 'ja-JP',
    }.entries) {
      final context = OPlusAccountSdkContext(
        installationId: 'fixture',
        locale: entry.key,
        timeZone: 'GMT+08:00',
        model: '',
      );
      expect(context.clientContext['languageTag'], entry.value);
      expect(context.clientContext['locale'], entry.key.replaceAll('-', '_'));
      final bridge = OPlusAccountWebBridge(
        clientHeaders: context.headers('fixture-trace'),
        clientContext: context.clientContext,
        envInfo: context.environment(),
        apiDomain: OPlusAccountSdkContext.apiDomain,
      );
      expect(bridge.userAgentSuffix, contains('AcLanguageTag/${entry.value} '));
      expect(
        bridge.userAgentSuffix,
        contains('AcLegacyLanguageTag/${entry.value} '),
      );
      expect(bridge.userAgentSuffix, contains('regionCode/CN '));
      expect(bridge.userAgentSuffix, contains('Business/account '));
      expect(bridge.userAgentSuffix, contains('deviceType/ANDROID '));
    }
  });
}
