import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';
import 'package:uuid/uuid.dart';

final oplusAccountSessionStoreProvider = Provider(
  (ref) => const OPlusAccountSessionStore(),
);

/// Persists validated SDK results without sharing other brands' credentials.
class OPlusAccountSessionStore {
  const OPlusAccountSessionStore();

  static const _key = PrivateAppState.oplusToken;

  Future<OPlusAccountSession?> load() async {
    final store = PrivateAppState.instance;
    await store.initialize();
    final value = store.readString(_key);
    if (value == null) return null;
    try {
      final decoded = jsonDecode(value);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      return OPlusAccountSession.fromLoginResponse(decoded);
    } on FormatException {
      throw const FormatException('Invalid stored OPlus account session');
    }
  }

  Future<OPlusAccountSession> acceptLoginResponse(
    Map<String, Object?> response,
  ) async {
    final session = OPlusAccountSession.fromLoginResponse(response);
    await PrivateAppState.instance.update({_key: jsonEncode(session.toJson())});
    return session;
  }

  Future<void> clear() async {
    await PrivateAppState.instance.update({
      _key: null,
      PrivateAppState.oplusBusinessToken: null,
    });
  }

  Future<String> installationId({required String packageName}) async {
    if (packageName.isEmpty) {
      throw ArgumentError('SDK package name is required');
    }
    final store = PrivateAppState.instance;
    await store.initialize();
    final current = store.readString(PrivateAppState.oplusInstallationId);
    if (current != null && current.isNotEmpty) return current;
    await store.update(
      {
        PrivateAppState.oplusInstallationId:
            '$packageName${const Uuid().v4().replaceAll('-', '')}',
      },
      when: (values) =>
          values[PrivateAppState.oplusInstallationId] == null ||
          values[PrivateAppState.oplusInstallationId] == '',
    );
    return store.readString(PrivateAppState.oplusInstallationId)!;
  }

  Future<OPlusBusinessAuthorization?> loadBusiness(
    OPlusAccountSession session,
  ) async {
    final store = PrivateAppState.instance;
    await store.initialize();
    final raw = store.readString(PrivateAppState.oplusBusinessToken);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) throw const FormatException();
      if (data['userId'] != session.userId ||
          data['deviceId'] != session.deviceId) {
        return null;
      }
      return OPlusBusinessAuthorization.fromSdkResponse(
        data,
        userId: session.userId,
        deviceId: session.deviceId,
      );
    } on FormatException {
      throw const FormatException(
        'Invalid stored OPlus business authorization',
      );
    }
  }

  Future<bool> persistAuthorizedSession(
    OPlusAccountSession session,
    OPlusBusinessAuthorization authorization, {
    required bool Function() isCurrent,
  }) {
    if (authorization.userId != session.userId ||
        authorization.deviceId != session.deviceId) {
      throw ArgumentError('Mismatched OPlus account authorization');
    }
    return PrivateAppState.instance.update({
      _key: jsonEncode(session.toJson()),
      PrivateAppState.oplusBusinessToken: jsonEncode(authorization.toJson()),
    }, when: (_) => isCurrent());
  }

  /// An expired request must not remove a session replaced by a later login.
  Future<bool> invalidate(
    OPlusAccountSession expected, {
    OPlusBusinessAuthorization? expectedBusiness,
  }) => PrivateAppState.instance.update(
    {_key: null, PrivateAppState.oplusBusinessToken: null},
    when: (current) {
      final raw = current[_key];
      final business = expectedBusiness == null
          ? null
          : jsonEncode(expectedBusiness.toJson());
      if (raw is! String ||
          current[PrivateAppState.oplusBusinessToken] != business) {
        return false;
      }
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map<String, dynamic>) return false;
        final stored = OPlusAccountSession.fromLoginResponse(decoded);
        return jsonEncode(stored.toJson()) == jsonEncode(expected.toJson());
      } on FormatException {
        return false;
      }
    },
  );
}
