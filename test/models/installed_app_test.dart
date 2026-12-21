import 'dart:typed_data';

import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InstalledApp', () {
    test('apps with the same values are equal', () {
      final a = InstalledApp(
        name: 'Chat',
        packageName: 'com.example.chat',
        isSystemApp: false,
        icon: Uint8List.fromList([1, 2, 3]),
      );
      final b = InstalledApp(
        name: 'Chat',
        packageName: 'com.example.chat',
        isSystemApp: false,
        icon: Uint8List.fromList([1, 2, 3]),
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('different package names make apps different', () {
      const a = InstalledApp(
        name: 'Chat',
        packageName: 'com.example.one',
        isSystemApp: false,
      );
      const b = InstalledApp(
        name: 'Chat',
        packageName: 'com.example.two',
        isSystemApp: false,
      );

      expect(a == b, false);
    });

    test('different icons make apps different', () {
      final a = InstalledApp(
        name: 'Chat',
        packageName: 'com.example.chat',
        isSystemApp: false,
        icon: Uint8List.fromList([1]),
      );
      final b = InstalledApp(
        name: 'Chat',
        packageName: 'com.example.chat',
        isSystemApp: false,
        icon: Uint8List.fromList([2]),
      );

      expect(a == b, false);
    });
  });
}
