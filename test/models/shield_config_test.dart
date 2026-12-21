import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShieldConfig', () {
    test('has sensible defaults', () {
      const config = ShieldConfig();

      expect(config.title, 'App blocked');
      expect(config.primaryLabel, 'Close');
      expect(config.secondaryLabel, isNull);
      expect(config.icon, isNull);
    });

    test('configs with the same values are equal', () {
      final a = ShieldConfig(
        title: 'Stay focused',
        icon: Uint8List.fromList([1, 2, 3]),
      );
      final b = ShieldConfig(
        title: 'Stay focused',
        icon: Uint8List.fromList([1, 2, 3]),
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('different titles make configs different', () {
      const a = ShieldConfig(title: 'One');
      const b = ShieldConfig(title: 'Two');

      expect(a == b, false);
    });

    test('different colors make configs different', () {
      const a = ShieldConfig(backgroundColor: Color(0xFF000000));
      const b = ShieldConfig(backgroundColor: Color(0xFFFFFFFF));

      expect(a == b, false);
    });

    test('different icons make configs different', () {
      final a = ShieldConfig(icon: Uint8List.fromList([1, 2, 3]));
      final b = ShieldConfig(icon: Uint8List.fromList([1, 2, 4]));

      expect(a == b, false);
    });
  });
}
