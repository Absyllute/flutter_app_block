export 'src/models/app_selection.dart';
export 'src/models/permission_state.dart';
export 'src/models/shield_config.dart';

import 'flutter_app_block_platform_interface.dart';
import 'src/models/permission_state.dart';

/// The single entry point for the plugin.
///
/// Use it like this:
/// ```dart
/// final blocker = AppBlocker.instance;
/// ```
class AppBlocker {
  AppBlocker._(); // private constructor: nobody can create extra copies

  /// The one shared instance.
  static final AppBlocker instance = AppBlocker._();

  /// Temporary method from the template. We'll delete it once we have real
  /// methods. It proves Dart can talk to Kotlin and Swift.
  Future<String?> getPlatformVersion() {
    return FlutterAppBlockPlatform.instance.getPlatformVersion();
  }

  /// Checks what is allowed right now, without asking the user.
  Future<PermissionState> checkPermission() {
    return FlutterAppBlockPlatform.instance.checkPermission();
  }

  /// Asks the user to allow whatever is missing, then returns the new state.
  ///
  /// On Android this sends the user to the system settings. When they
  /// come back, check the returned state to see if they turned everything on.
  Future<PermissionState> requestPermission() {
    return FlutterAppBlockPlatform.instance.requestPermission();
  }
}
