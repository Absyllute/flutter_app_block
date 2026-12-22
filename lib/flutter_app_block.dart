export 'src/models/app_selection.dart';
export 'src/models/installed_app.dart';
export 'src/models/permission_state.dart';
export 'src/models/shield_config.dart';
export 'src/app_picker_controller.dart';
export 'src/widgets/app_picker_scaffold.dart';
export 'src/widgets/app_picker_host.dart' show AppPickerBuilder, AppPickerStyle;
export 'src/widgets/app_picker_sheet.dart' hide AppPickerContent;
export 'src/blocker_actions.dart';
export 'src/models/blocked_app.dart';
export 'src/widgets/blocker_scaffold.dart';
export 'src/blocker_runner.dart' show BlockerBuilder, runBlockerScreen;

import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/widgets.dart'
    show BuildContext, MemoryImage, precacheImage;

import 'dart:ui' show PluginUtilities;

import 'src/blocker_runner.dart' show defaultBlockerScreen;

import 'flutter_app_block_platform_interface.dart';
import 'src/models/app_selection.dart';
import 'src/models/installed_app.dart';
import 'src/models/permission_state.dart';
import 'src/widgets/app_picker_host.dart';
import 'src/widgets/app_picker_sheet.dart';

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

  static const int _defaultIconSize = 96;

  // Every app on the phone, system apps included. null until a load succeeds.
  List<InstalledApp>? _loaded;

  // The load that is running right now, so callers can share it.
  Future<List<InstalledApp>>? _loading;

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

  bool _screenSet = false;

  /// Android only: sets your own block screen. [entryPoint] must be a
  /// top-level function marked `@pragma('vm:entry-point')`.
  Future<void> setBlockerScreen(void Function() entryPoint) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final handle = PluginUtilities.getCallbackHandle(entryPoint);
    if (handle == null) {
      throw ArgumentError.value(entryPoint, 'entryPoint', 'Not top-level.');
    }
    _screenSet = true;
    await FlutterAppBlockPlatform.instance.setBlockerScreen(
      handle.toRawHandle(),
    );
  }

  /// Blocks the apps in [selection], on top of any already blocked.
  ///
  /// They stay blocked until [unblock] is called.
  Future<void> block(AppSelection selection) async {
    if (selection.isEmpty) return;
    _checkSelection(selection);
    if (!_screenSet) await setBlockerScreen(defaultBlockerScreen);
    await FlutterAppBlockPlatform.instance.block(selection);
  }

  /// Unblocks the apps in [selection], or every app if you leave it out.
  Future<void> unblock({AppSelection? selection}) async {
    if (selection != null) {
      if (selection.isEmpty) return;
      _checkSelection(selection);
    }
    await FlutterAppBlockPlatform.instance.unblock(selection: selection);
  }

  /// Android only: blocks apps by package name, like
  /// `['com.google.android.youtube']`.
  Future<void> blockPackages(List<String> packageNames) {
    return block(AppSelection.fromPackageNames(packageNames));
  }

  /// Android only: unblocks these package names. An empty list does nothing.
  Future<void> unblockPackages(List<String> packageNames) {
    return unblock(selection: AppSelection.fromPackageNames(packageNames));
  }

  /// The package names of the blocked apps, sorted. Always empty on iOS.
  Future<List<String>> getBlockedPackages() async {
    if (defaultTargetPlatform != TargetPlatform.android) return const [];
    return FlutterAppBlockPlatform.instance.getBlockedPackages();
  }

  /// True if at least one app is blocked right now.
  Future<bool> isBlocking() {
    return FlutterAppBlockPlatform.instance.isBlocking();
  }

  // An iOS selection has no package names, so Android can't use it.
  void _checkSelection(AppSelection selection) {
    if (defaultTargetPlatform == TargetPlatform.android &&
        selection.packageNames.isEmpty) {
      throw ArgumentError.value(selection, 'selection', 'Not from Android.');
    }
  }

  /// Loads the app list ahead of time, so the picker opens without waiting.
  ///
  /// Pass a [context] (after the first frame) to also prepare the icons for
  /// drawing. Set [refresh] to load again, for example after the user installed
  /// an app. It never throws: if it fails, the next call simply tries again.
  Future<void> preloadInstalledApps({
    BuildContext? context,
    bool refresh = false,
  }) async {
    try {
      final apps = await _loadAll(refresh: refresh);
      if (context != null && context.mounted) _precacheIcons(apps, context);
    } catch (_) {
      // Preloading is only a head start, so a failure is fine here.
    }
  }

  /// Forgets the saved app list, so the next call loads it again.
  void clearInstalledAppsCache() {
    _loaded = null;
    _loading = null; // a load still running will not be saved
  }

  /// Android only: lists the apps that have a launcher icon, sorted by name.
  /// Use it to build your own app picker.
  ///
  /// * [showSystemApps]: also include apps that came with the phone and were
  ///   never updated (like Settings or the dialer). Off by default. Preinstalled
  ///   apps that were updated from the Play Store (YouTube, Chrome...) are
  ///   always listed.
  /// * [includeIcons]: load each app's icon as PNG bytes. Turn it off if you
  ///   only need names.
  /// * [iconSize]: icon width and height in pixels, from 16 to 512.
  /// * [refresh]: load again instead of using the saved list.
  ///
  /// With the default icon settings the list is loaded once, saved, and cannot
  /// be modified. Other icon settings always ask the phone and are not saved.
  ///
  /// Your own app is never in the list. On iOS this returns an empty list,
  /// because iOS doesn't let apps see what is installed.
  Future<List<InstalledApp>> getInstalledApps({
    bool showSystemApps = false,
    bool includeIcons = true,
    int iconSize = _defaultIconSize,
    bool refresh = false,
  }) async {
    if (iconSize < 16 || iconSize > 512) {
      throw ArgumentError.value(
        iconSize,
        'iconSize',
        'Must be from 16 to 512.',
      );
    }
    if (!includeIcons || iconSize != _defaultIconSize) {
      return FlutterAppBlockPlatform.instance.getInstalledApps(
        showSystemApps: showSystemApps,
        includeIcons: includeIcons,
        iconSize: iconSize,
      );
    }
    final all = await _loadAll(refresh: refresh);
    return _filter(all, showSystemApps);
  }

  /// Lets the user choose apps. The same call works on both platforms:
  ///
  /// * **Android:** opens a Flutter picker as a bottom sheet or a full screen
  ///   ([style]). Pass [builder] to use your own design, and [showSystemApps]
  ///   and [labels] to adjust it.
  /// * **iOS:** opens Apple's own picker. Apple decides how it looks, and
  ///   [showSystemApps], [labels], [style] and [builder] are ignored.
  ///
  /// Returns the choice, or `null` if the user cancelled. Pass [initialSelection]
  /// to start with some apps already ticked.
  ///
  /// Want a fully custom picker on Android? Build it from [getInstalledApps]
  /// and create the result with [AppSelection.fromPackageNames].
  Future<AppSelection?> openAppPicker(
    BuildContext context, {
    AppSelection? initialSelection,
    bool showSystemApps = false,
    AppPickerLabels labels = const AppPickerLabels(),
    AppPickerStyle style = AppPickerStyle.sheet,
    AppPickerBuilder? builder,
  }) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return FlutterAppBlockPlatform.instance.pickAppsNative(
        initial: initialSelection,
      );
    }

    // Open the sheet straight away. A saved list shows at once. Without one,
    // the sheet shows a spinner until the list arrives.
    final saved = _loaded;
    return showAppPicker(
      context,
      style: style,
      builder: builder,
      apps: saved == null ? null : _filter(saved, showSystemApps),
      appsFuture: saved == null
          ? getInstalledApps(showSystemApps: showSystemApps)
          : null,
      initialSelection: initialSelection,
      labels: labels,
    );
  }

  /// Returns the saved list, joins a running load, or starts a new one.
  Future<List<InstalledApp>> _loadAll({bool refresh = false}) async {
    if (!refresh) {
      final saved = _loaded;
      if (saved != null) return saved;
      final running = _loading;
      if (running != null) return running;
    }

    final future = _fetchAll();
    _loading = future;
    try {
      final apps = await future;
      // Save only if no newer load or clear happened meanwhile. Empty lists
      // (iOS, or something went wrong) are not saved.
      if (identical(_loading, future) && apps.isNotEmpty) _loaded = apps;
      return apps;
    } finally {
      if (identical(_loading, future)) _loading = null;
    }
  }

  Future<List<InstalledApp>> _fetchAll() async {
    final apps = await FlutterAppBlockPlatform.instance.getInstalledApps(
      showSystemApps: true, // we filter in Dart, so one list serves both cases
      includeIcons: true,
      iconSize: _defaultIconSize,
    );
    return List.unmodifiable(apps);
  }

  List<InstalledApp> _filter(List<InstalledApp> all, bool showSystemApps) {
    if (showSystemApps) return all;
    return List.unmodifiable(all.where((app) => !app.isSystemApp));
  }

  /// Decodes the icons now, so the list scrolls in smoothly later.
  void _precacheIcons(List<InstalledApp> apps, BuildContext context) {
    for (final app in apps) {
      final icon = app.icon;
      if (icon == null) continue;
      unawaited(precacheImage(MemoryImage(icon), context, onError: (_, _) {}));
    }
  }
}
