/// Cloud device fields retain the vendor's node metadata for reconnect.
class OPlusCloudDevice {
  OPlusCloudDevice._(this.fields);
  final Map<String, Object?> fields;

  factory OPlusCloudDevice.fromJson(Map<String, Object?> json) {
    for (final field in ['deviceUniqueId', 'model']) {
      if (json[field] is! String || (json[field] as String).trim().isEmpty) {
        throw const FormatException('Invalid OPlus cloud device');
      }
    }
    for (final field in [
      'mac',
      'microMac',
      'bleSecretMetadata',
      'deviceName',
    ]) {
      if (json[field] != null && json[field] is! String) {
        throw const FormatException('Invalid OPlus cloud device field');
      }
    }
    return OPlusCloudDevice._(Map.unmodifiable(json));
  }

  String get id => fields['deviceUniqueId']! as String;
  String get model => fields['model']! as String;
  String get address =>
      [
            if (RegExp(r'^(?:[0-9a-fA-F]{2}[:-]){5}[0-9a-fA-F]{2}$')
                .hasMatch(id))
              id,
            fields['mac'],
            fields['microMac'],
          ]
          .whereType<String>()
          .map((value) => value.trim())
          .firstWhere((value) => value.isNotEmpty, orElse: () => '');
  String get name =>
      (fields['deviceName'] as String?)?.trim().isNotEmpty == true
      ? (fields['deviceName'] as String).trim()
      : model;
  String get linkMetadata => (fields['bleSecretMetadata'] ?? '') as String;

  @override
  String toString() => 'OPlusCloudDevice';
}
