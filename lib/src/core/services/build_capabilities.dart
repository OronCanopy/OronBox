import 'package:flutter/foundation.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/network/client_attestation_interceptor.dart';

/// OPlus wire keys are injected per build and never committed.
class OPlusBuildKeys {
  const OPlusBuildKeys({
    required this.businessAppKey,
    required this.sdkAppKey,
    required this.sdkTransportKey,
    required this.healthSigningKey,
  });

  static OPlusBuildKeys? _fromBuild() {
    const keys = OPlusBuildKeys(
      businessAppKey: String.fromEnvironment('OB_OPLUS_BUSINESS_APP_KEY'),
      sdkAppKey: String.fromEnvironment('OB_OPLUS_SDK_APP_KEY'),
      sdkTransportKey: String.fromEnvironment('OB_OPLUS_SDK_TRANSPORT_KEY'),
      healthSigningKey: String.fromEnvironment('OB_OPLUS_HEALTH_SIGNING_KEY'),
    );
    return [
          keys.businessAppKey,
          keys.sdkAppKey,
          keys.sdkTransportKey,
          keys.healthSigningKey,
        ].any((key) => key.isEmpty)
        ? null
        : keys;
  }

  final String businessAppKey;
  final String sdkAppKey;
  final String sdkTransportKey;
  final String healthSigningKey;
}

/// Online services this build holds keys for. The two sets are independent.
class BuildCapabilities {
  const BuildCapabilities({required this.oronBoxServer, this.oplusKeys});

  @visibleForTesting
  static BuildCapabilities? debugOverride;

  static final _build = BuildCapabilities(
    oronBoxServer: const ClientAttestationConfig().key != null,
    oplusKeys: OPlusBuildKeys._fromBuild(),
  );

  static BuildCapabilities get current => debugOverride ?? _build;

  final bool oronBoxServer;
  final OPlusBuildKeys? oplusKeys;

  bool get oplusCloud => oplusKeys != null;
  bool get isOfficial => oronBoxServer && oplusCloud;
}

class UnofficialBuildException implements CodedError {
  const UnofficialBuildException();

  static const errorCode = 'unofficial_build';

  @override
  String get code => errorCode;

  @override
  String get message => 'This feature is only available in official builds';

  @override
  Object? get details => null;

  @override
  String toString() => message;
}
