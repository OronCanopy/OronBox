/// Account SDK login state. This is separate from wearable link credentials.
class OPlusAccountSession {
  OPlusAccountSession._({
    required this.userId,
    required this.deviceId,
    required this.idToken,
    required this.accessToken,
    required this.refreshToken,
    required this.countryCode,
    required this.username,
    required this.accountName,
    required this.avatarUrl,
    required this.primaryToken,
    required this.refreshTicket,
    required Map<String, String> secondaryTokens,
  }) : secondaryTokens = Map.unmodifiable(secondaryTokens);

  final String userId;
  final String deviceId;
  final String idToken;
  final String accessToken;
  final String refreshToken;
  final String countryCode;
  final String username;
  final String accountName;
  final String avatarUrl;
  final String primaryToken;
  final String refreshTicket;
  final Map<String, String> secondaryTokens;

  // AcOpenSetTokenExecutor requires all five identity and token fields.
  factory OPlusAccountSession.fromLoginResponse(Map<String, Object?> response) {
    final accountToken = response['accountToken'];
    if (accountToken is! Map) {
      throw const FormatException('Invalid OPlus account response');
    }
    String requiredString(Map values, String key) {
      final value = values[key];
      if (value is! String || value.trim().isEmpty) {
        throw const FormatException('Incomplete OPlus account response');
      }
      return value;
    }

    String optionalString(String key) {
      final value = response[key];
      if (value == null) return '';
      if (value is! String) {
        throw const FormatException('Invalid OPlus account response');
      }
      return value;
    }

    final secondary = <String, String>{};
    final rawSecondary = response['secondaryTokenMap'];
    if (rawSecondary != null) {
      if (rawSecondary is! Map) {
        throw const FormatException('Invalid OPlus business tokens');
      }
      for (final entry in rawSecondary.entries) {
        if (entry.key is! String || entry.value is! String) {
          throw const FormatException('Invalid OPlus business tokens');
        }
        secondary[entry.key as String] = entry.value as String;
      }
    }
    return OPlusAccountSession._(
      userId: requiredString(response, 'ssoid'),
      deviceId: requiredString(response, 'deviceId'),
      idToken: requiredString(accountToken, 'idToken'),
      accessToken: requiredString(accountToken, 'accessToken'),
      refreshToken: requiredString(accountToken, 'refreshToken'),
      countryCode: optionalString('countryCode'),
      username: optionalString('userName'),
      accountName: optionalString('accountName'),
      avatarUrl: optionalString('avatarUrl'),
      primaryToken: optionalString('primaryToken'),
      refreshTicket: response.containsKey('userToken')
          ? optionalString('userToken')
          : optionalString('refreshTicket'),
      secondaryTokens: secondary,
    );
  }

  /// Legacy package-scoped tokens are separate from v3 business authorization.
  String? secondaryTokenForPackage(String packageName) {
    final token = secondaryTokens[packageName];
    return token == null || token.trim().isEmpty ? null : token;
  }

  Map<String, Object?> toJson() => {
    'ssoid': userId,
    'deviceId': deviceId,
    'accountToken': {
      'idToken': idToken,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    },
    'countryCode': countryCode,
    'userName': username,
    'accountName': accountName,
    'avatarUrl': avatarUrl,
    'primaryToken': primaryToken,
    'userToken': refreshTicket,
    'secondaryTokenMap': secondaryTokens,
  };

  @override
  String toString() => 'OPlusAccountSession';
}
