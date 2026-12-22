import 'dart:typed_data';

/// The app that is being blocked right now.
class BlockedApp {
  const BlockedApp({required this.name, required this.packageName, this.icon});

  final String name;
  final String packageName;

  /// The app's icon as PNG bytes, if there is one.
  final Uint8List? icon;
}
