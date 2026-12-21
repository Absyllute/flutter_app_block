import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppSelection', () {
    test('empty has no apps and no categories', () {
      expect(AppSelection.empty.isEmpty, true);
      expect(AppSelection.empty.isNotEmpty, false);
    });

    test('is not empty when it has apps', () {
      const selection = AppSelection(
        encoded: 'abc',
        appCount: 2,
        categoryCount: 0,
      );
      expect(selection.isEmpty, false);
      expect(selection.isNotEmpty, true);
    });

    test('is not empty when it only has categories', () {
      const selection = AppSelection(
        encoded: 'abc',
        appCount: 0,
        categoryCount: 1,
      );
      expect(selection.isEmpty, false);
    });

    test('toJson then fromJson gives back an equal selection', () {
      const original = AppSelection(
        encoded: 'android:["com.example.app"]',
        appCount: 1,
        categoryCount: 0,
      );

      final restored = AppSelection.fromJson(original.toJson());

      expect(restored, original);
    });

    test('fromJson throws when a field is missing', () {
      expect(
        () => AppSelection.fromJson({'encoded': 'abc', 'appCount': 1}),
        throwsFormatException,
      );
    });

    test('fromJson throws when a field has the wrong type', () {
      expect(
        () => AppSelection.fromJson({
          'encoded': 'abc',
          'appCount': 'one',
          'categoryCount': 0,
        }),
        throwsFormatException,
      );
    });

    test('selections with the same values are equal', () {
      const a = AppSelection(encoded: 'x', appCount: 1, categoryCount: 0);
      const b = AppSelection(encoded: 'x', appCount: 1, categoryCount: 0);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('selections with different values are not equal', () {
      const a = AppSelection(encoded: 'x', appCount: 1, categoryCount: 0);
      const b = AppSelection(encoded: 'y', appCount: 1, categoryCount: 0);

      expect(a == b, false);
    });
  });
}
