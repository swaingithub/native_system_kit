
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:native_system_kit/native_system_kit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('NativeSystemKit initialization test', (WidgetTester tester) async {
    // Just verify the instance is accessible and doesn't crash on access
    expect(NativeSystemKit.instance, isNotNull);
    expect(NativeSystemKit.instance.power, isNotNull);
  });
}
