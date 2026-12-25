import 'dart:convert';

/// Public SDK bootstrap data carried between the host and its login window.
class OPlusAccountLoginRequest {
  OPlusAccountLoginRequest({
    required this.attemptId,
    required this.url,
    required this.apiDomain,
    required Set<String> origins,
    required Map<String, String> headers,
    required Map<String, Object?> context,
    required this.environment,
  }) : origins = Set.unmodifiable(origins),
       headers = Map.unmodifiable(headers),
       context = Map.unmodifiable(context);

  final String attemptId;
  final Uri url;
  final Uri apiDomain;
  final Set<String> origins;
  final Map<String, String> headers;
  final Map<String, Object?> context;
  final String environment;

  factory OPlusAccountLoginRequest.fromJson(Map<String, Object?> json) {
    try {
      final id = json['attemptId'];
      final environment = json['environment'];
      final origins = (json['origins'] as List).cast<String>().toSet();
      final url = Uri.parse(json['url'] as String);
      final api = Uri.parse(json['apiDomain'] as String);
      final headers = (json['headers'] as Map).cast<String, String>();
      final context = (json['context'] as Map).cast<String, Object?>();
      if (id is! String ||
          id.isEmpty ||
          environment is! String ||
          environment.isEmpty ||
          url.scheme != 'https' ||
          url.userInfo.isNotEmpty ||
          api.scheme != 'https' ||
          api.host.isEmpty ||
          api.userInfo.isNotEmpty ||
          api.origin != 'https://client-uc.heytapmobi.com' ||
          (api.path.isNotEmpty && api.path != '/') ||
          api.hasQuery ||
          api.hasFragment ||
          origins.isEmpty ||
          origins.any(
            (origin) =>
                origin != 'https://muc.heytap.com' &&
                origin != 'https://id.heytap.com',
          ) ||
          !origins.contains(url.origin)) {
        throw const FormatException();
      }
      for (final key in [
        'X-App-AcAppKey',
        'X-Biz-AppId',
        'X-Biz-AppKey',
        'X-Biz-Package',
        'X-App-AcPackage',
      ]) {
        if (headers[key]?.isNotEmpty != true) throw const FormatException();
      }
      final env = jsonDecode(environment);
      if (env is! Map ||
          context['GUID'] is! String ||
          (context['GUID'] as String).isEmpty) {
        throw const FormatException();
      }
      for (final key in ['appId', 'deviceId', 'pkgName', 'pkgNameSign']) {
        if (env[key] is! String || (env[key] as String).isEmpty) {
          throw const FormatException();
        }
      }
      return OPlusAccountLoginRequest(
        attemptId: id,
        url: url,
        apiDomain: api,
        origins: origins,
        headers: headers,
        context: context,
        environment: environment,
      );
    } catch (_) {
      throw const FormatException('Invalid OPlus login request');
    }
  }

  Map<String, Object?> toJson() => {
    'provider': 'oplus',
    'authorizationRequired': true,
    'attemptId': attemptId,
    'url': url.toString(),
    'apiDomain': apiDomain.toString(),
    'origins': origins.toList(),
    'headers': headers,
    'context': context,
    'environment': environment,
  };

  @override
  String toString() => 'OPlusAccountLoginRequest';
}
