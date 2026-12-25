import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html;
import 'package:html2md/html2md.dart' as html2md;
import 'package:pointycastle/export.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';

import 'firmware_catalog.dart';

class OPlusFirmwareCatalog implements FirmwareCatalog {
  OPlusFirmwareCatalog({Dio? dio}) : _dio = dio ?? createAppHttpTransport();
  final Dio _dio;
  static const _table = [
    'oppo1997',
    'baed2017',
    'java7865',
    '231uiedn',
    '09e32ji6',
    '0oiu3jdy',
    '0pej387l',
    '2dkliuyt',
    '20odiuye',
    '87j3id7w',
  ];

  static String _crypt(String value, String suffix, {bool decode = false}) {
    if (suffix.length != 15 || int.tryParse(suffix[0]) == null) {
      throw const FormatException('Invalid OPlus OTA envelope');
    }
    final key = Uint8List.fromList(
      utf8.encode('${_table[int.parse(suffix[0])]}${suffix.substring(4, 12)}'),
    );
    final cipher = CTRStreamCipher(AESEngine())
      ..init(
        !decode,
        ParametersWithIV(
          KeyParameter(key),
          Uint8List.fromList(md5.convert(key).bytes),
        ),
      );
    final result = cipher.process(
      Uint8List.fromList(decode ? base64Decode(value) : utf8.encode(value)),
    );
    return decode ? utf8.decode(result) : base64Encode(result);
  }

  static Map<String, String> encode(Map<String, Object?> request) {
    final random = Random.secure();
    const alphabet =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_';
    final suffix =
        '${random.nextInt(10)}${List.generate(14, (_) => alphabet[random.nextInt(alphabet.length)]).join()}';
    return {
      'version': '4',
      'params': '${_crypt(jsonEncode(request), suffix)}$suffix',
    };
  }

  static Map<String, dynamic> decode(String response) {
    if (response.length <= 15) {
      throw const FormatException('Invalid OPlus OTA response');
    }
    return jsonDecode(
      _crypt(
        response.substring(0, response.length - 15),
        response.substring(response.length - 15),
        decode: true,
      ),
    ) as Map<String, dynamic>;
  }

  @override
  Future<List<FirmwareRelease>> findUpdates(FirmwareCatalogQuery query) async {
    final match = RegExp(r'^([^_]+)_(\d+)\.([^.]+)\.([^_]+)_\d+_\d+$')
        .firstMatch(query.currentVersion);
    final identity = query.deviceIdentifier;
    if (match == null || identity == null || identity.isEmpty) {
      throw const FirmwareCatalogUnavailable();
    }
    final product = match[1]!;
    Future<List<Map>> request(String type, {bool baseline = false}) async {
      final branch = '${match[2]}.${match[3]}';
      final version = baseline
          ? '${product}_$branch.01_0001_197001010000'
          : query.currentVersion;
      final rom = baseline
          ? '${product}_${match[2]}_${match[3]}.01'
          : query.currentSoftwareVersion ?? '${match[3]}.${match[4]}';
      final response = await _dio.post<Object?>(
        'https://iota.coloros.com/post/Query_Update',
        data: encode({
          'version': '3',
          'otaPrefix': product,
          'productName': product,
          'otaVersion': version,
          'romVersion': rom,
          'imei': identity,
          'mode': 0,
          'language': query.language,
          'time': DateTime.now().millisecondsSinceEpoch,
          'androidVersion': 'unknown',
          'colorOSVersion': 'unknown',
          'registrationId': 'unknown',
          'type': type,
          'modules': [
            {'otaPkgType': '1', 'version': version},
          ],
        }),
        options: Options(responseType: ResponseType.json),
      );
      final envelope = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      if (envelope is! Map || envelope['resps'] is! String) {
        throw const FormatException('Invalid OPlus OTA response');
      }
      final body = decode(envelope['resps'] as String);
      if (body['resultCode'] != 1 || body['checkFailReason'] != null) {
        throw const FormatException('OPlus OTA query rejected');
      }
      return (body['modules'] as List? ?? const []).whereType<Map>().toList();
    }

    final normal = await request('0');
    var modules = normal;
    if (modules.any(
      (m) => m['new_version'] != null && m['type']?.toString() != '1',
    )) {
      modules = await request('1');
    }
    // Query_Update omits both the package and notes on an up-to-date watch.
    if (modules.isEmpty ||
        modules.every((m) => m['checkFailReason'] == 'no new version')) {
      modules = await request('1', baseline: true);
    }
    final result = <FirmwareRelease>[];
    for (final module in modules) {
      final url = Uri.tryParse(module['down_url']?.toString() ?? '');
      final version = module['new_version']?.toString() ?? '';
      if (module['type']?.toString() != '1') {
        if (module['checkFailReason'] == 'no new version') continue;
        throw const FormatException('OPlus OTA full package missing');
      }
      if (version.isEmpty ||
          !version.startsWith('${product}_') ||
          compareFirmwareVersions(version, query.currentVersion) < 0 ||
          url == null ||
          !url.hasAuthority ||
          url.scheme != 'https') {
        continue;
      }
      FirmwarePackage package(Map row, Uri location, {String? from}) =>
          FirmwarePackage(
            downloadUrl: location,
            fileName:
                row['patch_name']?.toString() ?? location.pathSegments.last,
            size: int.tryParse('${row['patch_size']}'),
            md5: row['patch_md5'] as String?,
            fromVersion: from,
          );
      final patches = <FirmwarePackage>[];
      for (final row in normal) {
        if (row['type']?.toString() != '0' || row['new_version'] != version) {
          continue;
        }
        final location = Uri.tryParse(row['down_url']?.toString() ?? '');
        if (location != null &&
            location.scheme == 'https' &&
            location.hasAuthority &&
            location != url) {
          patches.add(package(row, location, from: query.currentVersion));
        }
      }
      result.add(
        FirmwareRelease(
          version: version,
          product: product,
          releaseNotes: await _notes(module),
          fullPackage: package(module, url),
          incrementalPackages: patches,
        ),
      );
    }
    return result;
  }

  Future<String?> _notes(Map module) async {
    final url = Uri.tryParse(module['descNew']?.toString() ?? '');
    if (url != null && url.scheme == 'https' && url.host.isNotEmpty) {
      try {
        final response = await _dio.getUri<String>(
          url,
          options: Options(responseType: ResponseType.plain),
        );
        final body = html.parse(response.data ?? '').body;
        for (final node
            in body?.querySelectorAll('script,style,noscript') ?? []) {
          node.remove();
        }
        if (body != null && body.text.trim().isNotEmpty) {
          var source = body.innerHtml;
          // OTA pages may embed escaped paragraph tags in plain text.
          source = source
              .replaceAll(RegExp(r'&lt;/?p\s*&gt;', caseSensitive: false), '\n')
              .replaceAll(
                RegExp(r'\\u003c/?p\\u003e', caseSensitive: false),
                '\n',
              );
          if (source.contains('&lt;') || source.contains(r'\u003c')) {
            final decoded = html.parse(source).body?.text ?? source;
            if (decoded.contains('<')) source = decoded;
          }
          source = source
              .replaceAll('\r\n', '\n')
              .replaceAll('\r', '\n')
              .replaceAll(r'\n', '\n')
              .replaceAll('\n', '<br>\n');
          final notes = html2md
              .convert(source)
              .replaceAll('\r\n', '\n')
              .replaceAll('\r', '\n')
              .replaceAll(RegExp(r'<\/?p\s*>', caseSensitive: false), '\n')
              .replaceAll(RegExp(r'^\s*(本次推荐|更新日志)\s*$', multiLine: true), '')
              .replaceAll(RegExp(r'本次推荐\s*(?=本次推荐|更新日志|$)'), '')
              .replaceAll(RegExp(r'更新日志\s*(?=本次推荐|更新日志|$)'), '')
              .trim();
          if (notes.isNotEmpty) return notes;
        }
      } on DioException {
        // The OTA summary remains available when the notes page is offline.
      }
    }
    for (final key in ['share', 'extract']) {
      final text = module[key]?.toString().trim();
      if (text != null && text.isNotEmpty) return text;
    }
    return null;
  }
}
