import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/services/oauth_credential_store.dart';

class AstroBoxCreatorClient {
  AstroBoxCreatorClient(this._dio);
  static const _credentials = ProviderCredentialStore();
  final Dio _dio;
  final _cancel = CancelToken();
  int _astroEpoch = 0;
  Map<String, dynamic>? _astroAccount;
  Future<void>? _astroRefresh;
  final _astroFlows = <String, DateTime>{};

  Future<Object?> execute(String method, Map<String, Object?> params) async {
    switch (method) {
      case 'creator.astrobox.start':
        return _astroStart();
      case 'creator.astrobox.login':
        return _astroLogin(params);
      case 'creator.overview':
        return _overview(params);
      case 'creator.astrobox.disconnect':
        _astroEpoch++;
        _astroRefresh = null;
        _astroFlows.clear();
        await _credentials.delete(key: accountKey);
        _astroAccount = {};
        return {'disconnected': true};
      default:
        throw UnsupportedError(method);
    }
  }

  Future<void> close() async {
    _cancel.cancel('Creator client closed');
  }

  static const accountKey = 'oronbox.astrobox-creator.account';
  static const api = 'https://astrobox-api.astralsight.space';

  Future<Map<String, dynamic>> _astroCredentials() async {
    if (_astroAccount != null) return _astroAccount!;
    final epoch = _astroEpoch;
    final raw = await AstroBoxCreatorClient._credentials.read(key: accountKey);
    if (epoch != _astroEpoch) return _astroCredentials();
    return _astroAccount = raw == null
        ? {}
        : (jsonDecode(raw) as Map).cast<String, dynamic>();
  }

  Future<void> _saveAstroCredentials(Map<String, dynamic> value) async {
    final epoch = _astroEpoch;
    await AstroBoxCreatorClient._credentials.write(
      key: accountKey,
      value: jsonEncode(value),
    );
    if (epoch == _astroEpoch) _astroAccount = value;
  }

  Future<Object?> _astroRequest(String path, {bool retry = true}) async {
    final epoch = _astroEpoch;
    final credentials = await _astroCredentials();
    final token = credentials['token']?.toString();
    if (epoch != _astroEpoch || token == null || token.isEmpty) {
      throw const AstroBoxCreatorError('astrobox_creator_login_required');
    }
    try {
      final response = await _dio.get<Object?>(
        '$api$path',
        cancelToken: _cancel,
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
          headers: {'X-ASTROBOX-TOKEN': token},
        ),
      );
      if (epoch != _astroEpoch) {
        throw const AstroBoxCreatorError('astrobox_creator_login_required');
      }
      final body = response.data;
      if (body is Map &&
          (body['success'] == false ||
              body['errorCode']?.toString().isNotEmpty == true)) {
        throw StateError(
          body['error']?.toString() ??
              body['message']?.toString() ??
              'AstroBox request failed',
        );
      }
      return body;
    } on DioException catch (error) {
      if (epoch != _astroEpoch) {
        throw const AstroBoxCreatorError('astrobox_creator_login_required');
      }
      final body = error.response?.data;
      if (retry &&
          const {401, 403}.contains(error.response?.statusCode) &&
          !(body is Map &&
              const {'user-banned', 'social-banned'}.contains(body['error']))) {
        final current = await _astroCredentials();
        if (epoch != _astroEpoch) {
          throw const AstroBoxCreatorError('astrobox_creator_login_required');
        }
        if (current['token'] == token) {
          await (_astroRefresh ??=
              _refreshAstroCredentials(expectedToken: token).whenComplete(() {
                if (epoch == _astroEpoch) _astroRefresh = null;
              }));
        }
        if (epoch != _astroEpoch) {
          throw const AstroBoxCreatorError('astrobox_creator_login_required');
        }
        return _astroRequest(path, retry: false);
      }
      rethrow;
    }
  }

  Future<void> _refreshAstroCredentials({String? expectedToken}) async {
    final epoch = _astroEpoch;
    final stored = await AstroBoxCreatorClient._credentials.read(
      key: accountKey,
    );
    if (epoch != _astroEpoch || stored == null) {
      throw const AstroBoxCreatorError('astrobox_creator_login_required');
    }
    final old = _jsonObject(jsonDecode(stored));
    if (expectedToken != null && old['token'] != expectedToken) {
      throw const AstroBoxCreatorError('astrobox_creator_login_required');
    }
    final token = old['refreshToken']?.toString() ?? '';
    if (token.isEmpty) {
      throw const AstroBoxCreatorError('astrobox_creator_login_required');
    }
    try {
      final response = await _dio.post<Object?>(
        '$api/auth/refresh_token',
        data: {'refreshToken': token},
        options: Options(receiveTimeout: const Duration(seconds: 30)),
        cancelToken: _cancel,
      );
      final next = _jsonObject(response.data);
      if (next['token'] is! String || (next['token'] as String).isEmpty) {
        await _discardAstroRefresh(stored, epoch);
        throw const AstroBoxCreatorError('astrobox_creator_login_required');
      }
      final value = {...old, ...next};
      if (epoch != _astroEpoch ||
          !await AstroBoxCreatorClient._credentials.compareAndWrite(
            key: accountKey,
            expected: stored,
            value: jsonEncode(value),
          )) {
        throw const AstroBoxCreatorError('astrobox_creator_login_required');
      }
      if (epoch == _astroEpoch) _astroAccount = value;
    } on DioException catch (error) {
      if (const {400, 401, 403}.contains(error.response?.statusCode)) {
        await _discardAstroRefresh(stored, epoch);
        throw const AstroBoxCreatorError('astrobox_creator_login_required');
      }
      rethrow;
    }
  }

  Future<void> _discardAstroRefresh(String stored, int epoch) async {
    if (epoch == _astroEpoch &&
        await AstroBoxCreatorClient._credentials.compareAndWrite(
          key: accountKey,
          expected: stored,
          value: '{}',
        ) &&
        epoch == _astroEpoch) {
      _astroAccount = {};
    }
  }

  Map<String, dynamic> _astroStart() {
    _astroFlows.removeWhere((_, expires) => expires.isBefore(DateTime.now()));
    final state = base64UrlEncode(
      List.generate(32, (_) => Random.secure().nextInt(256)),
    );
    _astroFlows[state] = DateTime.now().add(const Duration(minutes: 15));
    return {
      'authorization_url': Uri.https(
        'cas.astralsight.space',
        '/login/oauth/authorize',
        {
          'client_id': '0fada617eb3ba5e1c2a3',
          'response_type': 'code',
          'redirect_uri': 'astroboxcc://auth/callback',
          'scope': 'profile',
          'state': state,
        },
      ).toString(),
      'callback': 'astroboxcc://auth/callback',
    };
  }

  Future<Map<String, dynamic>> _astroLogin(Map<String, Object?> params) async {
    final callback = Uri.parse(params['callback'] as String);
    final state = callback.queryParameters['state'];
    final expires = _astroFlows.remove(state);
    final code = callback.queryParameters['code'];
    if (callback.scheme != 'astroboxcc' ||
        callback.host != 'auth' ||
        callback.path != '/callback' ||
        expires == null ||
        expires.isBefore(DateTime.now()) ||
        code == null ||
        code.isEmpty) {
      throw const FormatException('Invalid AstroBox login callback');
    }
    final epoch = ++_astroEpoch;
    _astroRefresh = null;
    final response = await _dio.post<Object?>(
      '$api/auth/login',
      queryParameters: {'code': code, 'state': state},
      options: Options(receiveTimeout: const Duration(seconds: 30)),
      cancelToken: _cancel,
    );
    final value = _jsonObject(response.data);
    if (value['errorCode']?.toString().isNotEmpty == true ||
        value['token'] is! String ||
        (value['token'] as String).isEmpty) {
      throw StateError(value['error']?.toString() ?? 'AstroBox login failed');
    }
    if (epoch != _astroEpoch) {
      throw const AstroBoxCreatorError('astrobox_creator_login_required');
    }
    await _saveAstroCredentials(value);
    final profile = _jsonObject(await _astroRequest('/auth/api/me'));
    final credentials = await _astroCredentials();
    if (epoch != _astroEpoch) {
      throw const AstroBoxCreatorError('astrobox_creator_login_required');
    }
    await _saveAstroCredentials({...credentials, 'profile': profile});
    return {'profile': profile};
  }

  Future<Map<String, dynamic>> _overview(Map<String, Object?> params) async {
    final credentials = await _astroCredentials();
    if (credentials['token'] == null) return {'loginRequired': true};
    final query = Uri(
      queryParameters: {
        if (params['period'] != null && params['period'] != 'all')
          'period': params['period'].toString(),
        if (params['resourceId']?.toString().isNotEmpty == true)
          'resourceId': params['resourceId'].toString(),
      },
    ).query;
    final data = _jsonObject(
      await _astroRequest(
        '/dashboard/api/creator-console/home${query.isEmpty ? '' : '?$query'}',
      ),
    );
    final resources = await _astroRequest(
      '/analysis/api/creator-console/resources',
    );
    final profile = credentials['profile'] as Map?;
    return {
      ...data,
      'resources': resources,
      'accountName': profile?['displayName'] ?? profile?['username'],
    };
  }
}

Map<String, dynamic> _jsonObject(Object? value) =>
    (value is String ? jsonDecode(value) : value as Map)
        .cast<String, dynamic>();

class AstroBoxCreatorError implements CodedError {
  const AstroBoxCreatorError(this.code);
  @override
  final String code;
  @override
  String get message => code;
  @override
  Object? get details => null;
}
