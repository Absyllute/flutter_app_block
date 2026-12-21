import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppSelection.fromPackageNames', () {
    test('counts the apps and keeps the names', () {
      final selection = AppSelection.fromPackageNames([
        'com.test.beta',
        'com.test.alpha',
      ]);

      expect(selection.appCount, 2);
      expect(selection.categoryCount, 0);
      expect(selection.packageNames, ['com.test.alpha', 'com.test.beta']);
    });

    test('the order of the names does not matter', () {
      final a = AppSelection.fromPackageNames(['b', 'a', 'c']);
      final b = AppSelection.fromPackageNames(['c', 'a', 'b']);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('removes duplicates', () {
      final selection = AppSelection.fromPackageNames(['a', 'a', 'b', 'a']);

      expect(selection.appCount, 2);
      expect(selection.packageNames, ['a', 'b']);
    });

    test('ignores blank names', () {
      final selection = AppSelection.fromPackageNames(['a', '', '   ']);

      expect(selection.packageNames, ['a']);
    });

    test('no names gives the empty selection', () {
      expect(AppSelection.fromPackageNames([]), AppSelection.empty);
      expect(AppSelection.fromPackageNames(['', ' ']), AppSelection.empty);
    });

    test('survives toJson and fromJson', () {
      final original = AppSelection.fromPackageNames(['a', 'b']);

      final restored = AppSelection.fromJson(original.toJson());

      expect(restored, original);
      expect(restored.packageNames, ['a', 'b']);
    });
  });

  group('AppSelection.packageNames', () {
    test('is empty for the empty selection', () {
      expect(AppSelection.empty.packageNames, isEmpty);
    });

    test('is empty for selections that are not from Android', () {
      const ios = AppSelection(
        encoded: 'ios:abc',
        appCount: 3,
        categoryCount: 0,
      );

      expect(ios.packageNames, isEmpty);
    });

    test('is empty when the data is damaged', () {
      const broken = AppSelection(
        encoded: 'android:this is not json',
        appCount: 1,
        categoryCount: 0,
      );

      expect(broken.packageNames, isEmpty);
    });

    test('cannot be changed from outside', () {
      final selection = AppSelection.fromPackageNames(['a']);

      expect(() => selection.packageNames.add('b'), throwsUnsupportedError);
    });
  });
}
