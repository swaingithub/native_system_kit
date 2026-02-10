
import 'package:flutter_test/flutter_test.dart';
import 'package:native_system_kit/native_system_kit.dart';

void main() {
  test('NativeSystemKit instance', () {
    expect(NativeSystemKit.instance, isNotNull);
  });
}
