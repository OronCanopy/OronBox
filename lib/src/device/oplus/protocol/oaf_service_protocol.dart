import 'dart:convert';
import 'dart:typed_data';

class OafServiceUnavailable extends UnsupportedError {
  OafServiceUnavailable() : super('OAF device manager service unavailable');
}

class OafReader {
  OafReader(this.bytes);
  final List<int> bytes;
  int offset = 0;
  int number([int length = 1]) {
    var value = 0;
    for (final byte in take(length)) {
      value = value << 8 | byte;
    }
    return value;
  }

  List<int> take(int length) {
    if (length < 0 || offset + length > bytes.length) {
      throw const FormatException('Truncated OAF message');
    }
    final result = bytes.sublist(offset, offset + length);
    offset += length;
    return result;
  }

  String text() {
    final end = bytes.indexOf(59, offset);
    if (end < offset || end - offset > 128) {
      throw const FormatException('Invalid OAF string');
    }
    final value = utf8.decode(take(end - offset));
    offset++;
    return value;
  }

  void end() {
    if (offset != bytes.length) {
      throw const FormatException('Trailing OAF data');
    }
  }
}

List<int> oafNumber(int value, [int length = 2]) => [
  for (var i = length - 1; i >= 0; i--) value >> (i * 8) & 255,
];
List<int> oafText(String value) => [...utf8.encode(value), 59];

/// Endpoint, service discovery and channel negotiation payloads.
class OafServiceProtocol {
  static const profile = 'wear:devicemanager';
  static const localAgent = 1;
  static const incomingFiles = 103;
  static const files = 3;
  static const profiles = {
    1: profile,
    2: 'wear:notification',
    incomingFiles: 'system:filetransfer',
    files: 'system:filetransfer',
    4: 'wear:workout',
    5: 'wear:health2',
    37: 'wear:health.ftsport_record',
    8: 'wear:music',
    108: 'wear:musicft',
    208: 'wear:music.transfer',
    9: 'wear:weather',
    10: 'wear:clock',
    11: 'wear:oobe',
    13: 'wear:launcher',
    26: 'wear:sensordatacollect.msg',
    27: 'wear:ota',
    43: 'wear:soundRecorder',
    143: 'wear:soundRecorderFt',
    112: 'wear:launcher.ft',
    101: 'wear:netproxy2',
    102: 'wear:glyphix_sdk',
    267: 'wear:watchappservice',
    272: 'wear:watchappservice_file',
  };
  static int get _localProfileCount => profiles.length;
  static const channel = 1;

  static ({
    Uint8List response,
    int maxPayloadLength,
    bool negotiated,
    bool waitForQuery,
  })
  endpoint(
    List<int> packet,
    String peerId, {
    required bool ble,
    String? product,
    String? manufacturer,
  }) {
    final reader = OafReader(packet);
    final maxPayloadLength = ble ? 235 : 65525;
    final type = reader.number(), version = reader.number(2);
    if (type != 1 && type != 3) {
      throw const FormatException('Unsupported OAF endpoint negotiation');
    }
    reader.take(36);
    if (type == 3) {
      reader.end();
      return (
        // No endpoint cache: request a full offer.
        response: Uint8List.fromList([4, ...oafNumber(version), 3]),
        maxPayloadLength: maxPayloadLength,
        negotiated: false,
        waitForQuery: false,
      );
    }
    var maxPayload = maxPayloadLength;
    int? remoteProfiles;
    final counters = <int, List<int>>{};
    final limits = [0, ble ? 7680 : 131072, maxPayloadLength, 1022, 10000, 10];
    reader.number(); // CL/TL modes
    final features = reader.number();
    for (var i = 0; i < features; i++) {
      final key = reader.number();
      switch (key) {
        case >= 1 && <= 5:
          final width = key == 1 ? 4 : 2;
          final value = reader.number(width);
          if (value > limits[key]) {
            counters[key] = oafNumber(limits[key], width);
          }
          if (key == 2 && value < maxPayload) maxPayload = value;
        case 6 || 7 || 8:
          reader.take(reader.number());
        case 11:
          if (reader.number() == 1) counters[11] = [0];
        case 12:
          remoteProfiles = reader.number();
        case 10 || 13:
          reader.number();
        case 14:
          reader.take(6);
        default:
          throw const FormatException('Unknown OAF endpoint feature');
      }
    }
    // Version-zero offers may end in a reserved zero word.
    if (version == 0 &&
        packet.length - reader.offset == 4 &&
        reader.number(4) != 0) {
      throw const FormatException('Invalid OAF offer padding');
    }
    reader.end();

    void identity(int key, String? value) {
      if (value == null || value.isEmpty) return;
      final bytes = utf8.encode(value);
      if (bytes.length <= 32) counters[key] = [bytes.length, ...bytes];
    }

    identity(6, product);
    identity(7, manufacturer);
    identity(8, 'OronBox');
    counters[10] = [8];
    counters[12] = [_localProfileCount];
    counters[13] = [0];
    // The answer advertises the local version even for a version-zero offer.
    final response = Uint8List.fromList([
      2,
      0,
      1,
      ...utf8.encode(peerId),
      0,
      counters.length,
      for (final key in counters.keys.toList()..sort()) ...[
        key,
        ...counters[key]!,
      ],
    ]);
    return (
      response: response, maxPayloadLength: maxPayload, negotiated: true,
      // As the Offer recipient we also wait when both counts are equal.
      waitForQuery:
          remoteProfiles != null && remoteProfiles <= _localProfileCount,
    );
  }

  static Uint8List discoveryRequest() => Uint8List.fromList([
    1,
    3,
    0,
    0,
    0,
    0,
    profiles.values.toSet().length,
    for (final urn in profiles.values.toSet()) ...oafText(urn),
  ]);

  static Map<int, int> discoveryResponse(List<int> packet) {
    final reader = OafReader(packet);
    try {
      if (reader.number() != 2) {
        throw const FormatException('Invalid OAF discovery response');
      }
      final query = reader.number();
      if (query == 2 || query == 3) reader.take(4);
      final count = reader.number(2);
      final remote = <int, int>{};
      for (var i = 0; i < count; i++) {
        reader.text();
        reader.text();
        final agents = reader.number(2);
        for (var j = 0; j < agents; j++) {
          final id = reader.number(2);
          if (reader.offset < reader.bytes.length &&
              reader.bytes[reader.offset] == 61) {
            // Official compact records occupy 17 bytes and omit the other fields.
            reader.take(17);
            continue;
          }
          final urn = reader.text();
          final version = reader.number(2);
          final role = reader.number();
          reader.number(2);
          final service = profiles.keys
              .where(
                (k) => profiles[k] == urn && (role & 3) == (k == files ? 1 : 0),
              )
              .firstOrNull;
          if (service == null || (version != 0 && version >> 8 != 1)) {
            continue;
          }
          if (remote.containsKey(service) && remote[service] != id) {
            throw const FormatException('Ambiguous OAF service');
          }
          remote[service] = id;
        }
      }
      reader.end();
      if (!remote.containsKey(1)) throw OafServiceUnavailable();
      return remote;
    } on FormatException catch (e) {
      final hex = packet.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      throw FormatException(
        '${e.message} (offset=${reader.offset} len=${packet.length} hex=$hex)',
      );
    }
  }

  static Uint8List discoveryReply(List<int> query) {
    final reader = OafReader(query);
    final int type;
    final List<String> requested;
    try {
      if (reader.number() != 1) {
        throw const FormatException('Invalid OAF discovery query');
      }
      type = reader.number();
      if (type == 2 || type == 3) reader.take(4);
      final count = reader.number();
      requested = [for (var i = 0; i < count; i++) reader.text()];
      reader.end();
    } on FormatException catch (e) {
      final start = (reader.offset - 24).clamp(0, query.length);
      final end = (reader.offset + 48).clamp(0, query.length);
      final slice = query
          .sublist(start, end)
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      final tail = query
          .sublist((query.length - 24).clamp(0, query.length))
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      throw FormatException(
        'discoveryReply: ${e.message} (offset=${reader.offset} len=${query.length} slice[$start..$end]=$slice tail=$tail)',
      );
    }
    final include = profiles.entries
        .where((e) => requested.isEmpty || requested.contains(e.value))
        .toList();
    return Uint8List.fromList([
      2,
      type,
      if (type == 2 || type == 3) ...[0, 0, 0, 0],
      ...oafNumber(include.isNotEmpty ? 1 : 0),
      if (include.isNotEmpty) ...[
        ...oafText('OronBox'),
        ...oafText(''),
        ...oafNumber(include.length),
        for (final entry in include) ...[
          ...oafNumber(entry.key),
          ...oafText(entry.value),
          ...oafNumber(0x100),
          entry.key == files
              ? 0x14
              : entry.key == incomingFiles
              ? 0x15
              : 1,
          ...oafNumber(
            entry.key == files || entry.key == incomingFiles ? 30 : 10,
          ),
        ],
      ],
    ]);
  }

  static Uint8List openRequest(int service, int remote, List<int> sessions) =>
      Uint8List.fromList([
        1,
        ...oafNumber(remote),
        ...oafNumber(service),
        ...oafText(profiles[service]!),
        ...oafNumber(sessions.length),
        for (final sid in sessions) ...oafNumber(sid),
        for (var i = 0; i < sessions.length; i++)
          ...oafNumber(
            service == files || service == incomingFiles ? 100 + i : channel,
          ),
        for (var i = 0; i < sessions.length; i++) ...[4, i == 0 ? 1 : 0],
        for (final _ in sessions) 0,
      ]);

  static ({int service, int remote, List<int> ids, Uint8List reply})
  incomingChannels(Uint8List request, Map<int, int> agents) {
    final r = OafReader(request);
    if (r.number() != 1) throw const FormatException('Expected OAF open');
    final service = r.number(2);
    final remote = r.number(2);
    final urn = r.text();
    final dynamicIncomingFile =
        service == incomingFiles && profiles[service] == urn;
    if ((!dynamicIncomingFile && agents[service] != remote) ||
        profiles[service] != urn) {
      throw const FormatException('Unexpected OAF service peer');
    }
    final count = r.number(2);
    final fileTransfer = service == incomingFiles || service == files;
    if (fileTransfer ? count < 2 || count > 6 : count != 1) {
      throw const FormatException('Invalid OAF channel count');
    }
    final ids = [for (var i = 0; i < count; i++) r.number(2)];
    if (ids.toSet().length != count || ids.any((id) => id < 3 || id > 1023)) {
      throw const FormatException('Invalid OAF sessions');
    }
    final channels = [for (var i = 0; i < count; i++) r.number(2)];
    if (service == files &&
        channels.asMap().entries.any(
          (entry) => entry.value != 100 + entry.key,
        )) {
      throw const FormatException('Invalid OAF channel');
    }
    if (service != files &&
        service != incomingFiles &&
        channels.any((value) => value != channel)) {
      throw const FormatException('Invalid OAF channel');
    }
    if (service == incomingFiles) {
      // The watch file receiver omits reserved option words in this request.
      r.take(request.length - r.offset);
    } else {
      r.take(count * 3);
    }
    if (r.offset + 1 == request.length && request.last == 0) r.take(1);
    r.end();
    return (
      service: service,
      remote: remote,
      ids: ids,
      reply: Uint8List.fromList([
        2,
        ...oafNumber(remote),
        ...oafNumber(service),
        ...oafText(urn),
        0,
        ...oafNumber(count),
        for (final id in ids) ...oafNumber(id),
      ]),
    );
  }

  static bool isGlobalConfigReply(List<int> packet) =>
      packet.length == 8 &&
      packet.first == 8 &&
      packet.skip(1).take(4).every((byte) => byte == 0);

  static int acceptOpen(
    List<int> packet,
    int service,
    int remote,
    List<int> sessions,
  ) {
    final reader = OafReader(packet);
    if (reader.number() != 2 ||
        reader.number(2) != service ||
        reader.number(2) != remote ||
        reader.text() != profiles[service] ||
        reader.number() != 0) {
      throw const FormatException('OAF service connection rejected');
    }
    final count = reader.number(2);
    final fileTransfer = service == files || service == incomingFiles;
    if (count > sessions.length || count < (fileTransfer ? 2 : 1)) {
      throw const FormatException('Invalid OAF channel count');
    }
    for (var i = 0; i < count; i++) {
      if (reader.number(2) != sessions[i]) {
        throw const FormatException('Unexpected OAF channel');
      }
    }
    if (reader.offset + 1 == packet.length && packet.last == 0) {
      reader.take(1);
    }
    reader.end();
    return count;
  }
}
