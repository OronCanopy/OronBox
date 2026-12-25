import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/app/utils/byte_size.dart';

void main() {
  test('file sizes switch units without displaying a rounded 1024', () {
    expect(formatBytes(0), '0 B');
    expect(formatBytes(1023), '1023 B');
    expect(formatBytes(1024), '1.0 KB');
    expect(formatBytes(54339), '53.1 KB');
    expect(formatBytes(1048575), '1.0 MB');
    expect(formatBytes(1073741824), '1.0 GB');
  });
}
