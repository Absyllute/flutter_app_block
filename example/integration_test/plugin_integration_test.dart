import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Runs on a real device, so it proves Dart can reach the native code.
  testWidgets('checkPermission answers from the native side', (tester) async {
    final state = await AppBlocker.instance.checkPermission();

    expect(state, isA<PermissionState>());
  });
}
