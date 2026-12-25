import 'dart:typed_data';

/// The device format owns the meaning of the identifier and payload.
class HealthRawFile {
  const HealthRawFile({required this.id, required this.data});

  final String id;
  final Uint8List data;
}
