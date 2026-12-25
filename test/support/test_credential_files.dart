import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/storage/credential_file.dart';
import 'package:oronbox/src/core/storage/app_data_directory_io.dart';

/// Isolate credential files from the user's data and from other test cases.
Future<void> useTestCredentialFiles() async {
  final root = await Directory.systemTemp.createTemp(
    'oronbox-credentials-test-',
  );
  PrivateAppState.instanceForTesting = null;
  CredentialFile.directoryOpenerForTesting = (namespace) async =>
      IoAppDataDirectory(Directory('${root.path}/$namespace'));
  addTearDown(() async {
    PrivateAppState.instanceForTesting = null;
    CredentialFile.directoryOpenerForTesting = null;
    await root.delete(recursive: true);
  });
}
