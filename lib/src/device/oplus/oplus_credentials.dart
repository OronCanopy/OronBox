import 'dart:convert';

import 'package:oronbox/src/core/errors/coded_error.dart';

import 'protocol/generated/oaf_pairing.pb.dart' as pb;

class OPlusConnectionException implements CodedError {
  const OPlusConnectionException(this.code);
  @override
  final String code;
  @override
  String get message => '';
  @override
  Object? get details => null;
  @override
  String toString() => code;
}

/// Full OAF reconnect record, not the standalone 16-byte KSC.
class OPlusCredentials {
  static pb.KscRecord parse(String value) {
    try {
      final bytes = base64Decode(value.trim());
      if (bytes.length != 42) throw const FormatException();
      final record = pb.KscRecord.fromBuffer(bytes);
      if (record.remoteDeviceId.length != 6 ||
          record.localDeviceId.length != 6 ||
          record.alias.length != 6 ||
          record.ksc.length != 16 ||
          record.unknownFields.isNotEmpty) {
        throw const FormatException();
      }
      return record;
    } catch (_) {
      throw const OPlusConnectionException('oplus_credentials_invalid');
    }
  }

  static String normalize(String value) =>
      base64Encode(parse(value).writeToBuffer());
}
