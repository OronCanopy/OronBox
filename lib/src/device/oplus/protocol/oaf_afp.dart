import 'dart:typed_data';

/// AFP v0 fragmentation; channel reliability is negotiated separately.
class OafAfp {
  OafAfp({required this.maxPayloadLength, this.sequenced = false}) {
    if (maxPayloadLength < 8 || maxPayloadLength > 65535) {
      throw ArgumentError('Invalid AFP payload size');
    }
  }
  final int maxPayloadLength;
  final bool sequenced;
  final _partial = <int, BytesBuilder>{};
  final _received = <int, int>{};
  final _sent = <int, int>{};
  static const maxMessageLength = 131072;

  Iterable<Uint8List> encode(int session, List<int> payload) sync* {
    if (session < 0 ||
        session > 1023 ||
        payload.isEmpty ||
        payload.length > maxMessageLength) {
      throw ArgumentError('Invalid AFP message');
    }
    for (var offset = 0; offset < payload.length; offset += maxPayloadLength) {
      final end = (offset + maxPayloadLength).clamp(0, payload.length);
      final fragment = payload.length <= maxPayloadLength
          ? 0
          : offset == 0
          ? 1
          : end == payload.length
          ? 3
          : 2;
      final sequence = _sent[session] ?? 0;
      _sent[session] = (sequence + 1) & 0xffff;
      yield Uint8List.fromList([
        session >> 6,
        ((session & 63) << 2) | fragment,
        if (sequenced) ...[sequence >> 8, sequence & 255],
        ...payload.sublist(offset, end),
      ]);
    }
  }

  ({int session, Uint8List payload, Uint8List? acknowledgment})? decode(
    List<int> frame,
  ) {
    if (frame.length < 3) throw const FormatException('Invalid AFP frame');
    final header = sequenced && frame[0] & 16 == 0 ? 4 : 2;
    if (frame.length - header > maxPayloadLength || frame[0] >> 5 != 0) {
      throw const FormatException('Invalid AFP frame');
    }
    final session = ((frame[0] & 15) << 6) | (frame[1] >> 2);
    if (frame[0] & 16 != 0) {
      // Control frames never include the optional data-frame sequence field.
      if (frame[1] & 3 != 0 ||
          ![0, 1, 2].contains(frame[2]) ||
          (frame[2] != 2 && frame.length != 5) ||
          (frame[2] == 2 &&
              (frame.length < 4 || frame.length != 4 + frame[3] * 4))) {
        throw const FormatException('Invalid AFP control frame');
      }
      return null;
    }
    if (frame.length <= header) throw const FormatException('Empty AFP frame');
    Uint8List? ack;
    if (sequenced) {
      final sequence = (frame[2] << 8) | frame[3];
      final expected = _received[session];
      if (expected != null && sequence != expected) {
        _partial.remove(session);
        throw const FormatException('Discontinuous AFP sequence');
      }
      _received[session] = (sequence + 1) & 0xffff;
      ack = Uint8List.fromList([
        16 | (session >> 6),
        (session & 63) << 2,
        0,
        sequence >> 8,
        sequence & 255,
      ]);
    }
    final fragment = frame[1] & 3;
    final data = frame.sublist(header);
    if (fragment == 0) {
      if (_partial.remove(session) != null) {
        throw const FormatException('Interrupted AFP message');
      }
      return (
        session: session,
        payload: Uint8List.fromList(data),
        acknowledgment: ack,
      );
    }
    if (fragment == 1) {
      if (_partial.containsKey(session)) {
        throw const FormatException('Duplicate AFP first fragment');
      }
      if (_partial.length >= 32) {
        throw const FormatException('Too many AFP partial messages');
      }
      _partial[session] = BytesBuilder(copy: false);
    }
    final partial = _partial[session];
    if (partial == null) {
      throw const FormatException('Missing AFP first fragment');
    }
    if (partial.length + data.length > maxMessageLength) {
      _partial.remove(session);
      throw const FormatException('AFP message too large');
    }
    partial.add(data);
    if (fragment != 3) {
      return (session: session, payload: Uint8List(0), acknowledgment: ack);
    }
    _partial.remove(session);
    return (
      session: session,
      payload: partial.takeBytes(),
      acknowledgment: ack,
    );
  }

  void clear() {
    _partial.clear();
    _received.clear();
    _sent.clear();
  }
}

/// RFCOMM connectivity framing, before and after endpoint negotiation.
class OafRfcommFrames {
  OafRfcommFrames({this.lengthBytes = 2}) {
    if (lengthBytes != 1 && lengthBytes != 2) {
      throw ArgumentError('Invalid length field');
    }
  }
  final int lengthBytes;
  bool crc = false;
  final _buffer = <int>[];
  static int _crc(List<int> bytes) {
    var value = 0;
    for (final byte in bytes) {
      value ^= byte;
      for (var i = 0; i < 8; i++) {
        value = value & 1 != 0 ? (value >> 1) ^ 0xa001 : value >> 1;
      }
    }
    return value;
  }

  Uint8List encode(List<int> payload) {
    if (payload.isEmpty || payload.length > (lengthBytes == 1 ? 255 : 65535)) {
      throw ArgumentError('Invalid RFCOMM frame');
    }
    final header = [
      if (lengthBytes == 2) payload.length >> 8,
      payload.length & 255,
    ];
    final headerCrc = _crc(header), payloadCrc = _crc(payload);
    return Uint8List.fromList([
      ...header,
      if (crc) ...[headerCrc >> 8, headerCrc & 255],
      ...payload,
      if (crc) ...[payloadCrc >> 8, payloadCrc & 255],
    ]);
  }

  void add(List<int> bytes) {
    if (_buffer.length + bytes.length > 262144) {
      throw const FormatException('RFCOMM input overflow');
    }
    _buffer.addAll(bytes);
  }

  // Read one packet at a time so negotiation may change CRC between packets.
  Uint8List? take() {
    if (_buffer.length < lengthBytes) return null;
    final length = lengthBytes == 1
        ? _buffer[0]
        : (_buffer[0] << 8) | _buffer[1];
    if (length == 0) throw const FormatException('Empty RFCOMM frame');
    if (crc && lengthBytes != 2) {
      throw UnsupportedError('BLE CRC not negotiated');
    }
    final header = lengthBytes * (crc ? 2 : 1);
    final total = header + length + (crc ? 2 : 0);
    if (_buffer.length < total) return null;
    final payload = Uint8List.fromList(
      _buffer.sublist(header, header + length),
    );
    if (crc &&
        (_crc(_buffer.sublist(0, 2)) != ((_buffer[2] << 8) | _buffer[3]) ||
            _crc(payload) !=
                ((_buffer[total - 2] << 8) | _buffer[total - 1]))) {
      _buffer.clear();
      throw const FormatException('Invalid RFCOMM CRC');
    }
    _buffer.removeRange(0, total);
    return payload;
  }

  void clear() => _buffer.clear();
}
