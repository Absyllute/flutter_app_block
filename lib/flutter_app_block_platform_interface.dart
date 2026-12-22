import 'package:flutter_app_block/src/models/installed_app.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_app_block_pigeon.dart';
import 'src/models/permission_state.dart';
import 'src/models/app_selection.dart';

abstract class FlutterAppBlockPlatform extends PlatformInterface {
  /// Constructs a FlutterAppBlockPlatform.
  FlutterAppBlockPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterAppBlockPlatform _instance = PigeonFlutterAppBlock();

  /// The instance of [FlutterAppBlockPlatform] to use.
  ///
  /// Defaults to [PigeonFlutterAppBlock].
  static FlutterAppBlockPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterAppBlockPlatform] when
  /// they register themselves.
  static set instance(FlutterAppBlockPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<PermissionState> checkPermission() {
    throw UnimplementedError('checkPermission() has not been implemented.');
  }

  Future<PermissionState> requestPermission() {
    throw UnimplementedError('requestPermission() has not been implemented.');
  }

  Future<List<InstalledApp>> getInstalledApps({
    required bool showSystemApps,
    required bool includeIcons,
    required int iconSize,
  }) {
    throw UnimplementedError('getInstalledApps() has not been implemented.');
  }

  /// iOS: shows Apple's picker. Returns null if the user cancelled.
  Future<AppSelection?> pickAppsNative({AppSelection? initial}) {
    throw UnimplementedError('pickAppsNative() has not been implemented.');
  }

  Future<void> block(AppSelection selection, {Duration? duration}) {
    throw UnimplementedError('block() has not been implemented.');
  }

  Future<void> unblock({AppSelection? selection}) {
    throw UnimplementedError('unblock() has not been implemented.');
  }

  Future<bool> isBlocking() {
    throw UnimplementedError('isBlocking() has not been implemented.');
  }

  Future<void> setBlockerScreen(int callbackHandle) {
    throw UnimplementedError('setBlockerScreen() has not been implemented.');
  }
}
