import 'dart:async';

import 'package:oronbox/src/core/services/build_capabilities.dart';

/// Tests run without injected keys, so opt in to every online service here.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BuildCapabilities.debugOverride = const BuildCapabilities(
    oronBoxServer: true,
    oplusKeys: OPlusBuildKeys(
      businessAppKey: 'fixture-business-app-key',
      sdkAppKey: 'fixture-sdk-app-key',
      sdkTransportKey: 'fixture-sdk-transport-key',
      healthSigningKey: 'fixture-health-signing-key',
    ),
  );
  await testMain();
}
