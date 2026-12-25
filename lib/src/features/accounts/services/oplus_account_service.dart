import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_login_request.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_client.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_session_store.dart';
import 'package:uuid/uuid.dart';

final oplusAccountServiceProvider = Provider((ref) {
  final service = OPlusAccountService(
    store: ref.watch(oplusAccountSessionStoreProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

class OPlusAccountService {
  OPlusAccountService({
    OPlusAccountSessionStore? store,
    OPlusAccountSdkClient? client,
  }) : _store = store ?? const OPlusAccountSessionStore(),
       _client = client ?? OPlusAccountSdkClient();

  static final _log = getLogger('OPlusAccountService');

  final OPlusAccountSessionStore _store;
  final OPlusAccountSdkClient _client;
  OPlusAccountSession? _session;
  OPlusBusinessAuthorization? _business;
  Future<void>? _restoring;
  Future<void>? _signingOut;
  Future<OPlusBusinessAuthorization>? _refreshing;
  OPlusAccountSession? _refreshingSession;
  bool _loaded = false;
  bool _disposed = false;
  int _revision = 0;
  String? _attempt;
  String? _completing;

  Map<String, Object?> get status => {
    'provider': 'oplus',
    'signedIn': _session != null && _business != null,
    if (_session != null) 'userId': _session!.userId,
    if (_session?.username.isNotEmpty == true) 'username': _session!.username,
    if (_session?.avatarUrl.isNotEmpty == true)
      'avatarUrl': _session!.avatarUrl,
  };

  bool Function() accountGuard() {
    final revision = _revision;
    return () => !_disposed && revision == _revision && _session != null;
  }

  Future<void> restore() {
    if (_loaded) return Future.value();
    return _restoring ??= _restore().whenComplete(() => _restoring = null);
  }

  Future<void> _restore() async {
    // Saved credentials stay on disk for the next official build.
    if (!BuildCapabilities.current.oplusCloud) return;
    final revision = _revision;
    OPlusAccountSession? session;
    OPlusBusinessAuthorization? business;
    try {
      session = await _store.load();
      if (session != null) business = await _store.loadBusiness(session);
    } on FormatException catch (error, stack) {
      // An unreadable record means signed out, so the user can sign in again.
      _log.warning('Stored OPlus account is unreadable', error, stack);
    }
    if (_disposed || revision != _revision) return;
    _session = session;
    _business = business;
    _loaded = true;
  }

  void _requireCloud() {
    if (!BuildCapabilities.current.oplusCloud) {
      throw const UnofficialBuildException();
    }
  }

  Future<OPlusAccountSdkContext> _context(String deviceId) async =>
      OPlusAccountSdkContext.current(
        installationId: await _store.installationId(
          packageName: OPlusAccountSdkContext.profile['businessPackage']!,
        ),
        deviceId: deviceId,
      );

  Future<Map<String, Object?>> startLogin() async {
    _requireCloud();
    await _signingOut;
    await restore();
    await _signingOut;
    if (_disposed) throw const OPlusAccountException('cancelled');
    if (_session != null) {
      try {
        await businessAuthorization();
        return status;
      } on OPlusAccountException catch (error) {
        if (!error.expired && error.code != 'oplus_account_session_expired') {
          rethrow;
        }
      }
    }
    final id = const Uuid().v4();
    _attempt = id;
    final revision = ++_revision;
    final context = await _context('');
    await _client.initialize(context);
    if (_disposed || revision != _revision) {
      throw const OPlusAccountException('cancelled');
    }
    return OPlusAccountLoginRequest(
      attemptId: id,
      url: OPlusAccountSdkContext.loginUrl,
      apiDomain: OPlusAccountSdkContext.apiDomain,
      origins: OPlusAccountSdkContext.loginOrigins,
      headers: context.headers(
        '${OPlusAccountSdkContext.profile['businessAppId']}_login_${DateTime.now().millisecondsSinceEpoch}_${id.replaceAll('-', '').substring(0, 8)}',
      ),
      context: context.clientContext,
      environment: context.environment(),
    ).toJson();
  }

  Future<({OPlusAccountSession session, OPlusBusinessAuthorization business})>
  _authorize(OPlusAccountSession session) async {
    var current = session;
    try {
      final business = await _client.authorize(
        current,
        await _context(current.deviceId),
      );
      return (session: current, business: business);
    } on OPlusAccountException catch (error) {
      if (!error.expired) rethrow;
      current = await _client.refresh(
        current,
        await _context(current.deviceId),
      );
      final business = await _client.authorize(
        current,
        await _context(current.deviceId),
      );
      return (session: current, business: business);
    }
  }

  Future<Map<String, Object?>> completeLogin(
    String attemptId,
    Map<String, Object?> response,
  ) async {
    final revision = _revision;
    bool isCurrent() =>
        !_disposed && revision == _revision && _attempt == attemptId;
    if (attemptId.isEmpty || !isCurrent()) {
      throw const OPlusAccountException('cancelled');
    }
    final OPlusAccountSession session;
    try {
      session = OPlusAccountSession.fromLoginResponse(response);
    } on FormatException {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
    if (_completing == attemptId) throw const OPlusAccountException('conflict');
    _completing = attemptId;
    try {
      final authorized = await _authorize(session);
      if (!await _store.persistAuthorizedSession(
            authorized.session,
            authorized.business,
            isCurrent: isCurrent,
          ) ||
          !isCurrent()) {
        throw const OPlusAccountException('cancelled');
      }
      _session = authorized.session;
      _business = authorized.business;
      _loaded = true;
      _attempt = null;
      _revision++;
      return status;
    } finally {
      if (_completing == attemptId) _completing = null;
    }
  }

  void cancelLogin(String attemptId) {
    if (_attempt != attemptId) return;
    _attempt = null;
    _revision++;
  }

  Future<OPlusBusinessAuthorization> businessAuthorization() async {
    _requireCloud();
    await _signingOut;
    await restore();
    final session = _session;
    if (_disposed || session == null) {
      throw const OPlusAccountException('oplus_account_session_expired');
    }
    final business = _business;
    if (business != null && business.usableAt(DateTime.now())) return business;
    if (_refreshing != null && identical(_refreshingSession, session)) {
      return _refreshing!;
    }
    final operation = _refreshAuthorization(session);
    _refreshing = operation;
    _refreshingSession = session;
    return operation.whenComplete(() {
      if (identical(_refreshing, operation)) {
        _refreshing = null;
        _refreshingSession = null;
      }
    });
  }

  Future<OPlusBusinessAuthorization> _refreshAuthorization(
    OPlusAccountSession session,
  ) async {
    final revision = _revision;
    final priorBusiness = _business;
    bool isCurrent() =>
        !_disposed && revision == _revision && identical(_session, session);
    try {
      final authorized = await _authorize(session);
      if (!await _store.persistAuthorizedSession(
            authorized.session,
            authorized.business,
            isCurrent: isCurrent,
          ) ||
          !isCurrent()) {
        throw const OPlusAccountException('cancelled');
      }
      _session = authorized.session;
      _business = authorized.business;
      _revision++;
      return authorized.business;
    } on OPlusAccountException catch (error) {
      if (error.expired &&
          isCurrent() &&
          await _store.invalidate(session, expectedBusiness: priorBusiness) &&
          isCurrent()) {
        _session = null;
        _business = null;
      }
      rethrow;
    }
  }

  Future<void> signOut() =>
      _signingOut ??= _signOut().whenComplete(() => _signingOut = null);

  Future<void> _signOut() async {
    _revision++;
    _attempt = null;
    await _store.clear();
    _session = null;
    _business = null;
    _loaded = true;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _revision++;
    _attempt = null;
    _client.close();
  }
}
