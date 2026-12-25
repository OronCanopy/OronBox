import 'dart:convert';

/// Official storage values remain JSON text, including the distinction between
/// an absent key and a stored JSON null. Host metadata is not guest writable.
class PluginKeyValues {
  PluginKeyValues(Map<String, Object?> config)
    : _values = Map<String, String>.from(
        (config['astroboxStorage'] as Map?) ?? const {},
      );

  final Map<String, String> _values;
  static const _maxKeyBytes = 256;
  static const _maxValueBytes = 128 * 1024;
  static const _maxStoreBytes = 1024 * 1024;

  Object? call(String operation, List<Object?> arguments) {
    String key() {
      final value = arguments.first as String;
      if (utf8.encode(value).length > _maxKeyBytes) {
        throw const FormatException('Storage key exceeds 256 bytes');
      }
      return value;
    }

    switch (operation) {
      case 'get':
        return _values[key()];
      case 'has':
        return _values.containsKey(key());
      case 'keys':
        return _values.keys.toList()..sort();
      case 'remove':
        _values.remove(key());
        return null;
      case 'clear':
        _values.clear();
        return null;
      case 'set':
        final name = key();
        final value = arguments[1] as String;
        if (utf8.encode(value).length > _maxValueBytes) {
          throw const FormatException('Storage value exceeds 128 KiB');
        }
        jsonDecode(value);
        final next = {..._values, name: value};
        // Match the encoded JSON object quota, rather than the host envelope.
        final encoded =
            '{${next.entries.map((e) => '${jsonEncode(e.key)}:${e.value}').join(',')}}';
        if (utf8.encode(encoded).length > _maxStoreBytes) {
          throw const FormatException('Storage exceeds 1 MiB');
        }
        _values[name] = value;
        return null;
      default:
        throw UnsupportedError('Unknown storage operation $operation');
    }
  }

  Map<String, Object?> applyTo(Map<String, Object?> config) => {
    ...config,
    'astroboxStorage': Map<String, String>.of(_values),
  };
}
