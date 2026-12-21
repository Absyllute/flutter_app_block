import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show listEquals;

/// What the block screen looks like.
///
/// The same settings are used on both platforms. They are limited to what iOS
/// allows (Apple only lets you change text, colors and an icon), so the
/// Android screen can look the same.
class ShieldConfig {
  const ShieldConfig({
    this.title = 'App blocked',
    this.subtitle = 'This app is blocked right now.',
    this.primaryLabel = 'Close',
    this.secondaryLabel,
    this.backgroundColor = const Color(0xFF121212),
    this.titleColor = const Color(0xFFFFFFFF),
    this.subtitleColor = const Color(0xFFB0B0B0),
    this.primaryButtonColor = const Color(0xFF6750A4),
    this.icon,
  });

  final String title;
  final String subtitle;

  /// Text on the main button.
  final String primaryLabel;

  /// Text on the second button. If null, there is no second button.
  final String? secondaryLabel;

  final Color backgroundColor;
  final Color titleColor;
  final Color subtitleColor;
  final Color primaryButtonColor;

  /// A PNG image shown on the block screen. Optional.
  final Uint8List? icon;

  @override
  bool operator ==(Object other) =>
      other is ShieldConfig &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.primaryLabel == primaryLabel &&
      other.secondaryLabel == secondaryLabel &&
      other.backgroundColor == backgroundColor &&
      other.titleColor == titleColor &&
      other.subtitleColor == subtitleColor &&
      other.primaryButtonColor == primaryButtonColor &&
      listEquals(other.icon, icon);

  @override
  int get hashCode => Object.hash(
    title,
    subtitle,
    primaryLabel,
    secondaryLabel,
    backgroundColor,
    titleColor,
    subtitleColor,
    primaryButtonColor,
    icon == null ? null : Object.hashAll(icon!),
  );
}
