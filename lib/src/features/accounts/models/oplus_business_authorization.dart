/// The v3 business token returned by the account SDK's authorize endpoint.
class OPlusBusinessAuthorization {
  const OPlusBusinessAuthorization({
    required this.userId,
    required this.deviceId,
    required this.accessToken,
    required this.idToken,
    required this.refreshToken,
    this.accessExpiresAtMs,
    this.refreshExpiresAtMs,
    this.accessRefreshAdvanceSeconds,
    this.refreshAdvanceSeconds,
  });

  final String userId;
  final String deviceId;
  final String accessToken;
  final String idToken;
  final String refreshToken;
  final int? accessExpiresAtMs;
  final int? refreshExpiresAtMs;
  final int? accessRefreshAdvanceSeconds;
  final int? refreshAdvanceSeconds;

  factory OPlusBusinessAuthorization.fromSdkResponse(
    Map<String, Object?> response, {
    required String userId,
    required String deviceId,
  }) {
    final token = response['v3BizTokenResp'];
    if (token is! Map || userId.isEmpty || deviceId.isEmpty) {
      throw const FormatException('Invalid OPlus business authorization');
    }
    String requiredString(String key) {
      final value = token[key];
      if (value is! String || value.trim().isEmpty) {
        throw const FormatException('Incomplete OPlus business authorization');
      }
      return value;
    }

    int? optionalInteger(String key) {
      final raw = token[key];
      if (raw == null) return null;
      final value = raw is int
          ? raw
          : raw is String
          ? int.tryParse(raw)
          : null;
      if (value == null) {
        throw const FormatException('Invalid OPlus authorization lifetime');
      }
      return value;
    }

    return OPlusBusinessAuthorization(
      userId: userId,
      deviceId: deviceId,
      accessToken: requiredString('accessToken'),
      idToken: requiredString('idToken'),
      refreshToken: requiredString('refreshToken'),
      accessExpiresAtMs: optionalInteger('accessTokenExp'),
      refreshExpiresAtMs: optionalInteger('refreshTokenExp'),
      accessRefreshAdvanceSeconds: optionalInteger('accessTokenRfAdv'),
      refreshAdvanceSeconds: optionalInteger('refreshTokenRfAdv'),
    );
  }

  bool usableAt(DateTime now) {
    final access = accessExpiresAtMs ?? 0;
    final refresh = refreshExpiresAtMs ?? 0;
    final accessDeadline = access - (accessRefreshAdvanceSeconds ?? 0) * 1000;
    final refreshDeadline = refresh - (refreshAdvanceSeconds ?? 0) * 1000;
    // AcOpenInnerAccountClient retains cached tokens for negative SDK bounds.
    if (accessDeadline < 0 || refreshDeadline < 0) return true;
    if (access == 0 && refresh == 0) return false;
    return now.millisecondsSinceEpoch < accessDeadline &&
        now.millisecondsSinceEpoch < refreshDeadline;
  }

  Map<String, Object?> toJson() => {
    'userId': userId,
    'deviceId': deviceId,
    'v3BizTokenResp': {
      'accessToken': accessToken,
      'idToken': idToken,
      'refreshToken': refreshToken,
      if (accessExpiresAtMs != null) 'accessTokenExp': accessExpiresAtMs,
      if (refreshExpiresAtMs != null) 'refreshTokenExp': refreshExpiresAtMs,
      if (accessRefreshAdvanceSeconds != null)
        'accessTokenRfAdv': accessRefreshAdvanceSeconds,
      if (refreshAdvanceSeconds != null)
        'refreshTokenRfAdv': refreshAdvanceSeconds,
    },
  };

  @override
  String toString() => 'OPlusBusinessAuthorization';
}
