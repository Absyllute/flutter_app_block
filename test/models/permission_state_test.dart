import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PermissionState', () {
    test('granted() is granted and has nothing missing', () {
      final state = PermissionState.granted();

      expect(state.isGranted, true);
      expect(state.missing, isEmpty);
    });

    test('denied state is not granted', () {
      final state = PermissionState(
        status: PermissionStatus.denied,
        missing: [PermissionRequirement.accessibility],
      );

      expect(state.isGranted, false);
      expect(state.missing, [PermissionRequirement.accessibility]);
    });

    test('the missing list cannot be changed from outside', () {
      final state = PermissionState(
        status: PermissionStatus.denied,
        missing: [PermissionRequirement.notifications],
      );

      expect(
        () => state.missing.add(PermissionRequirement.accessibility),
        throwsUnsupportedError,
      );
    });

    test('states with the same values are equal', () {
      final a = PermissionState(
        status: PermissionStatus.denied,
        missing: [PermissionRequirement.familyControls],
      );
      final b = PermissionState(
        status: PermissionStatus.denied,
        missing: [PermissionRequirement.familyControls],
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('states with different missing items are not equal', () {
      final a = PermissionState(
        status: PermissionStatus.denied,
        missing: [PermissionRequirement.familyControls],
      );
      final b = PermissionState(
        status: PermissionStatus.denied,
        missing: [PermissionRequirement.accessibility],
      );

      expect(a == b, false);
    });
  });
}
