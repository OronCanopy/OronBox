import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/plugins/storage/plugin_key_values.dart';

void main() {
  test(
    'official storage preserves JSON text and distinguishes missing from null',
    () {
      final storage = PluginKeyValues(const {});
      expect(storage.call('get', ['missing']), isNull);
      storage.call('set', ['null', 'null']);
      storage.call('set', ['settings', '{ "quality": "high" }']);
      expect(storage.call('get', ['null']), 'null');
      expect(storage.call('has', ['null']), isTrue);
      expect(storage.call('get', ['settings']), '{ "quality": "high" }');
      final restored = PluginKeyValues(storage.applyTo({'unrelated': true}));
      expect(restored.call('keys', []), ['null', 'settings']);
      restored.call('remove', ['null']);
      restored.call('remove', ['absent']);
      expect(restored.call('has', ['null']), isFalse);
      restored.call('clear', []);
      expect(restored.call('keys', []), isEmpty);
      expect(restored.applyTo({'unrelated': true})['unrelated'], isTrue);
    },
  );

  test('invalid or oversized writes leave the previous value intact', () {
    final storage = PluginKeyValues(const {});
    storage.call('set', ['a', 'true']);
    expect(() => storage.call('set', ['a', 'invalid']), throwsFormatException);
    expect(
      () => storage.call('set', ['a', '"${'x' * (128 * 1024)}"']),
      throwsFormatException,
    );
    expect(
      () => storage.call('set', ['字' * 86, 'false']),
      throwsFormatException,
    );
    expect(storage.call('get', ['a']), 'true');
  });
}
