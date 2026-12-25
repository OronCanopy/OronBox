import 'package:dio/dio.dart';

import '../storage/app_data_directory.dart';
import '../network/verified_download.dart';
import 'asr.dart';

Future<void> downloadModelFile({
  required Dio dio,
  required AppDataDirectory directory,
  required Uri source,
  Uri? fallbackSource,
  required String name,
  required int bytes,
  required String checksum,
  required CancelToken cancel,
  required void Function(int) onProgress,
}) async {
  try {
    await downloadVerifiedFile(
      dio: dio,
      directory: directory,
      source: source,
      fallbackSource: fallbackSource,
      name: name,
      bytes: bytes,
      checksum: checksum,
      cancel: cancel,
      onProgress: onProgress,
    );
  } on VerifiedDownloadException catch (error) {
    throw AsrFailure(switch (error.code) {
      'download_failed' => 'model_download',
      'download_checksum' => 'model_checksum',
      _ => error.code,
    });
  }
}
