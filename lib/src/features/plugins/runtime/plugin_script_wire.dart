import 'dart:convert';
import 'dart:typed_data';

/// Script WIT values use tagged JSON; Web IPC remains ordinary JSON.
Object? decodeScriptWit(Object? value) {
  if (value is List) return value.map(decodeScriptWit).toList();
  if (value is! Map) return value;
  if (value.length == 1 && value[r'$bytes'] is String) {
    return base64Decode(value[r'$bytes'] as String).toList();
  }
  if (value.length == 1 && value[r'$int'] is String) {
    return int.parse(value[r'$int'] as String);
  }
  if (value.containsKey('tag')) {
    return {'case': value['tag'], 'value': decodeScriptWit(value['val'])};
  }
  return value.map(
    (key, item) => MapEntry(key.toString(), decodeScriptWit(item)),
  );
}

Object? encodeScriptWit(
  Object? value, {
  Object? type,
  Map<String, Object?> types = const {},
}) {
  if (type is String && types.containsKey(type)) {
    return encodeScriptWit(value, type: types[type], types: types);
  }
  if (value != null && (type == 'u64' || type == 's64')) {
    return {r'$int': value.toString()};
  }
  if (type is Map) {
    if (type['result'] case final List result) {
      return encodeScriptWit(value, type: result.firstOrNull, types: types);
    }
    if (type['option'] case final List option) {
      return value == null
          ? null
          : encodeScriptWit(value, type: option.first, types: types);
    }
    if (type['list'] case final List list) {
      if (list.single == 'u8') {
        return {r'$bytes': base64Encode((value as List).cast<int>())};
      }
      return (value as List)
          .map((item) => encodeScriptWit(item, type: list.single, types: types))
          .toList();
    }
    if (type['record'] case final Map fields) {
      final record = value as Map;
      return fields.map(
        (name, fieldType) => MapEntry(
          name.toString(),
          encodeScriptWit(record[name], type: fieldType, types: types),
        ),
      );
    }
    if (type['variant'] case final Map cases) {
      final variant = value as Map;
      final name = variant['case'];
      return {
        'tag': name,
        if (cases[name] != null)
          'val': encodeScriptWit(
            variant['value'],
            type: cases[name],
            types: types,
          ),
      };
    }
  }
  if (value is Uint8List) return {r'$bytes': base64Encode(value)};
  if (value is int && value.abs() > 9007199254740991) {
    return {r'$int': value.toString()};
  }
  if (value is List) return value.map(encodeScriptWit).toList();
  if (value is! Map) return value;
  if (value.containsKey('case')) {
    return {
      'tag': value['case'],
      if (value['value'] != null) 'val': encodeScriptWit(value['value']),
    };
  }
  return value.map(
    (key, item) => MapEntry(key.toString(), encodeScriptWit(item)),
  );
}
