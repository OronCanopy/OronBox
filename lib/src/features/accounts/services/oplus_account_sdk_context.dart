import 'dart:convert';
import 'dart:ui';

import 'package:oronbox/src/core/services/build_capabilities.dart';

/// SDK metadata for the account flow, separate from wearable model metadata.
class OPlusAccountSdkContext {
  const OPlusAccountSdkContext({
    required this.installationId,
    this.deviceId = '',
    required this.locale,
    required this.timeZone,
    required this.model,
  });

  factory OPlusAccountSdkContext.current({
    required String installationId,
    String deviceId = '',
  }) {
    final offset = DateTime.now().timeZoneOffset.inMinutes;
    final absolute = offset.abs();
    final zone =
        'GMT${offset < 0 ? '-' : '+'}'
        '${(absolute ~/ 60).toString().padLeft(2, '0')}:'
        '${(absolute % 60).toString().padLeft(2, '0')}';
    return OPlusAccountSdkContext(
      installationId: installationId,
      deviceId: deviceId,
      locale: PlatformDispatcher.instance.locale.toLanguageTag(),
      timeZone: zone,
      model: '',
    );
  }

  final String installationId;
  final String deviceId;
  final String locale;
  final String timeZone;
  final String model;

  // The account H5 does not accept script-tag variants such as zh-Hans-SG.
  static String accountLanguageFor(String locale) {
    final tag = locale.replaceAll('_', '-');
    if (tag.toLowerCase().startsWith('zh')) {
      return RegExp(
            r'(^|-)(Hant|TW|HK|MO)(-|$)',
            caseSensitive: false,
          ).hasMatch(tag)
          ? 'zh-TW'
          : 'zh-CN';
    }
    return tag;
  }

  // SDK 3.1 protocol constants and public client metadata from the supplied APK.
  // Keys come from the build. No account tokens belong here.
  static Map<String, String> get profile => {
    "businessAppId": "30129205",
    "businessAppKey": BuildCapabilities.current.oplusKeys?.businessAppKey ?? '',
    "sdkAppKey": BuildCapabilities.current.oplusKeys?.sdkAppKey ?? '',
    "sdkTransportKey":
        BuildCapabilities.current.oplusKeys?.sdkTransportKey ?? '',
    "h5Origin": "https://muc.heytap.com",
    "apiOrigin": "https://client-uc.heytapmobi.com",
    "businessPackage": "com.heytap.health",
    "businessVersion": "6.11.10_611314d_261125",
    "businessVersionCode": "6111000",
    "sdkPackage": "com.oplus.account.open.sdk",
    "sdkAccountId": "31288517",
    "sdkPackageSignature": "00e7ec6745698936072925f64fc2a3e8",
    "rsaPublicKey": "30819f300d06092a864886f70d010101050003818d0030818902818100e98125b956467aff1be1fb03177b3acea2435d8aea6ebee323e11549cb8e1bc960eea65e07dfbcfdd3b036e9155d17331ec8b510078aec0c869777108e0e5963596fbf2bdeae17932c0ed385501c3b56539c9488dc613bff603404ba5f09a17a0ebb2d587f76f9b1b4e94ee553725f7bb40b8b27c3e819ed8aecddc1d5e510a90203010001",
  };

  static Uri get loginUrl => Uri.parse('${profile['h5Origin']}/v3/sdk/login');
  static Uri get apiDomain => Uri.parse('${profile['apiOrigin']}/');
  static Set<String> get loginOrigins => {
    profile['h5Origin']!,
    'https://id.heytap.com',
  };

  Map<String, String> headers(String traceId) => {
    if (model.isNotEmpty) 'X-Device-Model': Uri.encodeQueryComponent(model),
    'X-Device-ClientType': 'ANDROIDSDK',
    'X-App-DeviceId': deviceId,
    'X-App-AcAppKey': profile['sdkAppKey']!,
    'X-Context-Country': 'CN',
    'X-Context-MaskRegion': 'CN',
    'X-Device-Brand': 'heytap',
    'X-Context-TimeZone': timeZone,
    'X-Context-Locale': locale.replaceAll('-', '_'),
    'X-App-AcPackage': profile['sdkPackage']!,
    'X-App-AcVersion': '3.1.0',
    'X-App-OverseaClient': 'false',
    'X-App-HostPackage': profile['businessPackage']!,
    'X-App-HostVersion': profile['businessVersion']!,
    'X-Biz-Package': profile['businessPackage']!,
    'X-Biz-Version': profile['businessVersion']!,
    'X-Biz-Version-Code': profile['businessVersionCode']!,
    'X-Biz-AppKey': profile['businessAppKey']!,
    'X-Biz-AppId': profile['businessAppId']!,
    'X-Biz-TraceId': traceId,
    'X-App-TraceId': traceId,
    'X-SDK-TYPE': 'open',
    'X-SDK-VERSION': '3.1.0',
    'X-Sys-DUID': installationId,
  };

  Map<String, Object?> get clientContext => {
    'GUID': installationId,
    'model': model,
    'deviceId': deviceId,
    'ColorOsVersion': '0',
    'packageName': profile['businessPackage'],
    'fromPackageName': profile['businessPackage'],
    'appVersion': profile['businessVersion'],
    'openId': installationId,
    'language': locale.split('-').first,
    'languageTag': accountLanguageFor(locale),
    'deviceRegion': 'CN',
    'locale': locale.replaceAll('-', '_'),
    'timeZone': timeZone,
    'isHTExp': false,
  };

  String environment() => jsonEncode({
    'appId': profile['sdkAccountId'],
    'deviceId': deviceId.isEmpty ? installationId : deviceId,
    'pkgName': profile['sdkPackage'],
    'pkgNameSign': profile['sdkPackageSignature'],
    // AcEnvUtil also sends an empty envParam when collection is unavailable.
    'envParam': '',
  });
}
