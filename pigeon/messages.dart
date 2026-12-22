import 'package:pigeon/pigeon.dart';

// This file defines the calls between Dart and the native code.
// After editing it, regenerate everything with:
//   dart run pigeon --input pigeon/messages.dart
//
// The "Dto" types below are only for passing data across. The public
// types users see (PermissionState and so on) live in lib/src/models.

enum PermissionStatusDto { granted, denied, restricted, notDetermined }

enum PermissionRequirementDto { familyControls, accessibility, notifications }

class PermissionStateDto {
  PermissionStateDto({required this.status, required this.missing});

  PermissionStatusDto status;

  // The "?" inside the list is a Pigeon requirement. We filter out nulls in Dart.
  List<PermissionRequirementDto?> missing;
}

class InstalledAppDto {
  InstalledAppDto({
    required this.name,
    required this.packageName,
    required this.isSystemApp,
    this.icon,
  });

  String name;
  String packageName;
  bool isSystemApp;
  Uint8List? icon;
}

/// An AppSelection in a form that can cross to native code.
class AppSelectionDto {
  AppSelectionDto({
    required this.encoded,
    required this.appCount,
    required this.categoryCount,
  });

  String encoded;
  int appCount;
  int categoryCount;
}

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'flutter_app_block',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/com/absyllute/flutter_app_block/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.absyllute.flutter_app_block'),
    swiftOut: [
      'ios/flutter_app_block/Sources/flutter_app_block/Messages.g.swift',
    ],
  ),
)
@HostApi()
abstract class FlutterAppBlockPluginApi {
  /// Returns the system version of the host platform.
  String getPlatformVersion();

  /// Looks at the current permissions without asking the user for anything.
  PermissionStateDto checkPermission();

  /// Asks the user for whatever is missing, then returns the new state.
  /// It's async because the user might leave the app to flip a switch.
  @async
  PermissionStateDto requestPermission();

  /// Android only. Lists the apps that have a launcher icon.
  /// iOS returns an empty list because it doesn't let apps see what's installed.
  @async
  List<InstalledAppDto?> getInstalledApps(
    bool includeSystemApps,
    bool includeIcons,
    int iconSizePx,
  );

  /// iOS: shows Apple's app picker and returns what the user chose
  /// (null if they cancelled). [initial] is what starts out ticked.
  /// Android never calls this, it uses a Flutter picker instead.
  @async
  AppSelectionDto? pickAppsNative(AppSelectionDto? initial);

  /// Adds apps to the blocked list. A null duration means until unblocked.
  void block(AppSelectionDto selection, int? durationMillis);

  /// Removes apps from the blocked list. A null selection removes all.
  void unblock(AppSelectionDto? selection);

  /// True if at least one app is blocked right now.
  bool isBlocking();

  /// Android only. Remembers which Dart function draws the block screen.
  void setBlockerScreen(int callbackHandle);
}
