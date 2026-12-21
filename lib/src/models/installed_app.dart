import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;

/// An app installed on the phone (Android only).
///
/// Use it to build your own app picker. To block apps, you'll turn the
/// ones the user picks into an `AppSelection`.
class InstalledApp {
  const InstalledApp({
    required this.name,
    required this.packageName,
    required this.isSystemApp,
    this.icon,
  });

  /// The name the user sees, like "YouTube".
  final String name;

  /// The unique id of the app, like "com.google.android.youtube".
  final String packageName;

  /// True for apps that came with the phone and were never updated.
  final bool isSystemApp;

  /// The app icon as PNG bytes, or null if icons were not requested
  /// (or this icon couldn't be loaded). Show it with `Image.memory`.
  final Uint8List? icon;

  @override
  bool operator ==(Object other) =>
      other is InstalledApp &&
      other.name == name &&
      other.packageName == packageName &&
      other.isSystemApp == isSystemApp &&
      listEquals(other.icon, icon);

  @override
  int get hashCode => Object.hash(
    name,
    packageName,
    isSystemApp,
    icon == null ? null : Object.hashAll(icon!),
  );

  @override
  String toString() => 'InstalledApp($name, $packageName)';
}
