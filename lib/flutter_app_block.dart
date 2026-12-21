export 'src/models/app_selection.dart';
export 'src/models/permission_state.dart';
export 'src/models/shield_config.dart';
export 'src/models/installed_app.dart';
export 'src/widgets/app_picker_sheet.dart';

import 'package:flutter_app_block/flutter_app_block.dart';

import 'flutter_app_block_platform_interface.dart';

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

  /// Android only: lists the apps that have a launcher icon, sorted by name.
  /// Use it to build your own app picker.
  ///
  /// * [showSystemApps]: also include apps that came with the phone and were
  ///   never updated (like Settings or the dialer). Off by default. Preinstalled
  ///   apps that were updated from the Play Store (YouTube, Chrome...) are
  ///   always listed.
  /// * [includeIcons]: load each app's icon as PNG bytes. Turn it off if you
  ///   only need names, because icons make the call slower and the result bigger.
  /// * [iconSize]: icon width and height in pixels, from 16 to 512.
  ///
  /// Your own app is never in the list. On iOS this returns an empty list,
  /// because iOS doesn't let apps see what is installed.
  Future<List<InstalledApp>> getInstalledApps({
    bool showSystemApps = false,
    bool includeIcons = true,
    int iconSize = 96,
  }) async {
    if (iconSize < 16 || iconSize > 512) {
      throw ArgumentError.value(
        iconSize,
        'iconSize',
        'Must be from 16 to 512.',
      );
    }
    return FlutterAppBlockPlatform.instance.getInstalledApps(
      showSystemApps: showSystemApps,
      includeIcons: includeIcons,
      iconSize: iconSize,
    );
  }
}
