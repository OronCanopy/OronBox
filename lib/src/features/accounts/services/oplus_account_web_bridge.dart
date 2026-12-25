import 'dart:async';
import 'dart:convert';

import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';

/// The account SDK's H5 callbacks. Native WebView origin checks own access.
class OPlusAccountWebBridge {
  OPlusAccountWebBridge({
    required Map<String, String> clientHeaders,
    required Map<String, Object?> clientContext,
    required this.envInfo,
    required this.apiDomain,
    this.onToast,
    this.onPageFinished,
  }) : _headers = Map.unmodifiable(clientHeaders),
       _context = Map.unmodifiable(clientContext) {
    if (apiDomain.scheme != 'https' ||
        apiDomain.userInfo.isNotEmpty ||
        apiDomain.hasQuery ||
        apiDomain.hasFragment ||
        (apiDomain.path.isNotEmpty && apiDomain.path != '/') ||
        apiDomain.host.isEmpty) {
      throw ArgumentError('Expected an HTTPS account API domain');
    }
  }

  static const handlerName = 'OPlusAccount';
  final Map<String, String> _headers;
  final Map<String, Object?> _context;
  final String envInfo;
  final Uri apiDomain;
  final void Function(String message)? onToast;
  final void Function(Map<String, Object?> result)? onPageFinished;

  OPlusAccountWebBridge pageBridge(
    void Function(Map<String, Object?> result) onFinished,
  ) => OPlusAccountWebBridge(
    clientHeaders: _headers,
    clientContext: _context,
    envInfo: envInfo,
    apiDomain: apiDomain,
    onToast: onToast,
    onPageFinished: onFinished,
  );

  Future<Map<String, Object?>> dispatch(
    List<Object?> arguments, {
    required Set<String> allowedOrigins,
    required Future<Map<String, Object?>> Function(Uri url, bool observe)
    openPage,
  }) async {
    if (!_started ||
        _closed ||
        arguments.isEmpty ||
        (arguments.first != 'vip.openAndObserveWebview' &&
            arguments.first != 'vip.openNewWebView')) {
      return handle(arguments);
    }
    final params = arguments.length > 1 ? arguments[1] : null;
    final content = params is Map ? params['content'] : null;
    final uri = content is String ? Uri.tryParse(content) : null;
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.userInfo.isNotEmpty ||
        !allowedOrigins.contains(uri.origin)) {
      return const {'code': 2, 'message': 'Account page unavailable'};
    }
    try {
      final result = await openPage(
        uri,
        arguments.first == 'vip.openAndObserveWebview',
      );
      return _success(result);
    } catch (_) {
      return const {'code': 2, 'message': 'Account page unavailable'};
    }
  }

  String get userAgentSuffix {
    final language = _context['languageTag'];
    final tag =
        language is String &&
            RegExp(r'^[a-zA-Z]{2,3}(?:-[a-zA-Z]{2,4}){1,2}$').hasMatch(language)
        ? language
        : 'zh-CN';
    // g61/a initializes the supplied Android SDK with this protocol flavor.
    return 'HeytapJsApi/1.0 Business/account deviceType/ANDROID AcLanguageTag/$tag '
        'AcLegacyLanguageTag/$tag regionCode/CN isThird/1 X-BusinessSystem/heytap';
  }

  final _result = Completer<OPlusAccountSession?>();
  OPlusAccountSession? _pending;
  bool _started = false;
  bool _closed = false;

  Future<OPlusAccountSession?> get result => _result.future;

  void begin() {
    if (_started || _closed) throw StateError('Account login already started');
    _started = true;
  }

  Map<String, Object?> _success([Object? data]) => {
    'code': 0,
    if (data != null) 'data': data,
  };

  Map<String, Object?> handle(List<Object?> arguments) {
    if (!_started ||
        _closed ||
        arguments.isEmpty ||
        arguments.first is! String) {
      return const {'code': 1, 'message': 'Account callback unavailable'};
    }
    final method = arguments.first as String;
    final raw = arguments.length > 1 ? arguments[1] : null;
    if (raw != null && raw is! Map) {
      return const {'code': 1, 'message': 'Invalid account callback'};
    }
    final params = raw is Map ? raw : const {};
    switch (method) {
      case 'account.getClientHeader':
        // The H5 API's CORS allowlist excludes this native-only SDK header.
        return _success(
          Map<String, String>.of(_headers)..remove('X-Biz-Version-Code'),
        );
      case 'vip.getClientContext':
        return _success(_context);
      case 'account.get_duid':
        final id = _context['GUID'];
        if (id is! String || id.isEmpty) {
          return const {'code': 1, 'message': 'Account device ID unavailable'};
        }
        return _success({'X-Client-DUID': id});
      case 'vip.getToken':
        final session = _pending;
        if (session == null) {
          return const {'code': 1, 'message': 'Not signed in'};
        }
        return _success({
          'token': session.accessToken,
          'ssoid': session.userId,
          'accountName': session.accountName,
          'country': session.countryCode,
        });
      case 'account.getIdToken':
        final session = _pending;
        if (session == null) {
          return const {'code': 1, 'message': 'Not signed in'};
        }
        return _success({'idToken': session.idToken});
      case 'account.getEnvInfo':
        if (envInfo.isEmpty) {
          return const {
            'code': 1,
            'message': 'Account environment unavailable',
          };
        }
        return _success({'envInfo': envInfo});
      case 'account.getCurrentDomain':
        return _success({'domain': apiDomain.toString()});
      case 'accountExternalSdk.setToken':
        _pending = null;
        try {
          _pending = _parseLoginResponse(params['loginResp']);
          return _success();
        } on FormatException {
          return const {'code': 1, 'message': 'Invalid account login response'};
        }
      case 'accountExternalSdk.invalidToken':
        _pending = null;
        return _success();
      case 'vip.onFinish':
      case 'common.close':
      case 'account.onFinishAllWebView':
        if (onPageFinished != null) {
          _closed = true;
          _result.complete(null);
          onPageFinished!(Map<String, Object?>.from(params));
          return _success();
        }
        if (params['nextAction'] == 'login_success') {
          try {
            _pending = _parseLoginResponse(params['loginResp']);
          } on FormatException {
            _pending = null;
            return const {
              'code': 1,
              'message': 'Invalid account login response',
            };
          }
        } else if (params['nextAction'] != null) {
          _pending = null;
        }
        _closed = true;
        _result.complete(_pending);
        _pending = null;
        return _success();
      case 'vip.setTitle':
      case 'vip.setClientTitle':
      case 'vip.setPageConfig':
        return _success();
      case 'vip.makeToast':
      case 'common.toast':
        final message =
            params[method == 'vip.makeToast' ? 'content' : 'message'];
        if (message is! String || message.trim().isEmpty) {
          return const {'code': 2, 'message': 'Toast message unavailable'};
        }
        onToast?.call(message);
        return _success();
      default:
        return const {'code': 1, 'message': 'Unsupported account callback'};
    }
  }

  OPlusAccountSession _parseLoginResponse(Object? value) {
    // JsApiObject.getString serializes an object-valued loginResp in the SDK,
    // while desktop window codecs deliver nested maps as Map<Object?, Object?>.
    final decoded = value is String ? jsonDecode(value) : value;
    if (decoded is! Map || decoded.keys.any((key) => key is! String)) {
      throw const FormatException();
    }
    return OPlusAccountSession.fromLoginResponse(
      Map<String, Object?>.from(decoded),
    );
  }

  void cancel() {
    _closed = true;
    _pending = null;
    if (!_result.isCompleted) _result.complete(null);
  }

  /// Install before the H5 modules choose their native bridge implementation.
  static String bootstrap(Set<String> origins) {
    if (origins.isEmpty ||
        origins.any((value) {
          final uri = Uri.tryParse(value);
          return uri == null ||
              uri.scheme != 'https' ||
              uri.host.isEmpty ||
              uri.userInfo.isNotEmpty ||
              uri.origin != value;
        })) {
      throw ArgumentError('Expected HTTPS security origins');
    }
    return '''
(() => {
  const allowed = ${jsonEncode(origins.toList())};
  if (globalThis !== globalThis.top || !allowed.includes(location.origin)) return;
  globalThis.HeytapNativeApi = {
    invoke(method, parameters, callbackId) {
      const reply = response => {
        if (method === 'account.getClientHeader' && response?.code === 0 && response.data) {
          // Match AcDeviceInfoUtil's form-factor values using this WebView's UA.
          const agent = globalThis.navigator?.userAgent || '';
          if (!response.data['X-Device-HardwareType'] && agent) {
            response.data['X-Device-HardwareType'] = /iPad/i.test(agent) ? 'pad' :
              /Android|iPhone|iPod/i.test(agent) ? (/Mobile|iPhone|iPod/i.test(agent) ? 'Mobile' : 'pad') : 'pc';
          }
        }
        if (globalThis.HeytapJsApi && typeof globalThis.HeytapJsApi.callback === 'function') {
          globalThis.HeytapJsApi.callback(callbackId, response);
        }
      };
      let values;
      try {
        values = typeof parameters === 'string' ? JSON.parse(parameters) : parameters;
      } catch (_) {
        reply({code: 1, message: 'Invalid account callback'});
        return true;
      }
      Promise.resolve().then(() =>
        globalThis.webviewAll.callHandler('$handlerName', method, values || {})
      ).then(reply, () => reply({code: 1, message: 'Account callback unavailable'}));
      return true;
    }
  };
  const originalPrompt = globalThis.prompt;
  globalThis.prompt = function(message, defaultValue) {
    if (globalThis !== globalThis.top || !allowed.includes(location.origin) ||
        typeof message !== 'string' || !message.startsWith('webBridge:')) {
      return originalPrompt.call(globalThis, message, defaultValue);
    }
    try {
      const request = JSON.parse(message.slice('webBridge:'.length));
      if (typeof request.method !== 'string' ||
          !['string', 'number'].includes(typeof request.callbackId)) return '';
      globalThis.HeytapNativeApi.invoke(request.method, request.arguments, request.callbackId);
    } catch (_) {}
    return '';
  };
})();
''';
  }
}
