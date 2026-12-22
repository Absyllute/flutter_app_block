import 'package:flutter/foundation.dart';
import 'package:flutter_app_block/flutter_app_block.dart';

import 'flutter_app_block_platform_interface.dart';
import 'src/messages.g.dart';

/// An implementation of [FlutterAppBlockPlatform] that uses Pigeon, for
/// non-web platforms.
class PigeonFlutterAppBlock extends FlutterAppBlockPlatform {
  /// Creates a new plugin implementation instance.
  PigeonFlutterAppBlock({@visibleForTesting FlutterAppBlockPluginApi? api})
    : _hostApi = api ?? FlutterAppBlockPluginApi();

  final FlutterAppBlockPluginApi _hostApi;

  @override
  Future<void> block(AppSelection selection, {Duration? duration}) {
    return _hostApi.block(_toSelectionDto(selection), duration?.inMilliseconds);
  }

  @override
  Future<void> unblock({AppSelection? selection}) {
    return _hostApi.unblock(
      selection == null ? null : _toSelectionDto(selection),
    );
  }

  @override
  Future<void> setBlockerScreen(int callbackHandle) =>
      _hostApi.setBlockerScreen(callbackHandle);

  @override
  Future<bool> isBlocking() => _hostApi.isBlocking();

  @override
  Future<String?> getPlatformVersion() async {
    return _hostApi.getPlatformVersion();
  }

  @override
  Future<PermissionState> checkPermission() async {
    return _toPermissionState(await _hostApi.checkPermission());
  }

  @override
  Future<PermissionState> requestPermission() async {
    return _toPermissionState(await _hostApi.requestPermission());
  }

  @override
  Future<List<InstalledApp>> getInstalledApps({
    required bool showSystemApps,
    required bool includeIcons,
    required int iconSize,
  }) async {
    final dtos = await _hostApi.getInstalledApps(
      showSystemApps,
      includeIcons,
      iconSize,
    );

    return dtos
        .whereType<InstalledAppDto>() // drops any nulls
        .map(
          (dto) => InstalledApp(
            name: dto.name,
            packageName: dto.packageName,
            isSystemApp: dto.isSystemApp,
            icon: dto.icon,
          ),
        )
        .toList();
  }

  @override
  Future<AppSelection?> pickAppsNative({AppSelection? initial}) async {
    final result = await _hostApi.pickAppsNative(
      initial == null
          ? null
          : AppSelectionDto(
              encoded: initial.encoded,
              appCount: initial.appCount,
              categoryCount: initial.categoryCount,
            ),
    );

    if (result == null) return null; // the user cancelled

    return AppSelection(
      encoded: result.encoded,
      appCount: result.appCount,
      categoryCount: result.categoryCount,
    );
  }
}

/// Turns the raw data from native code into the public [PermissionState].
PermissionState _toPermissionState(PermissionStateDto dto) {
  return PermissionState(
    status: switch (dto.status) {
      PermissionStatusDto.granted => PermissionStatus.granted,
      PermissionStatusDto.denied => PermissionStatus.denied,
      PermissionStatusDto.restricted => PermissionStatus.restricted,
      PermissionStatusDto.notDetermined => PermissionStatus.notDetermined,
    },
    missing: dto.missing
        .whereType<PermissionRequirementDto>() // drops any nulls
        .map(
          (requirement) => switch (requirement) {
            PermissionRequirementDto.familyControls =>
              PermissionRequirement.familyControls,
            PermissionRequirementDto.accessibility =>
              PermissionRequirement.accessibility,
            PermissionRequirementDto.notifications =>
              PermissionRequirement.notifications,
          },
        )
        .toList(),
  );
}

/// Turns a public [AppSelection] into the form that crosses to native code.
AppSelectionDto _toSelectionDto(AppSelection selection) {
  return AppSelectionDto(
    encoded: selection.encoded,
    appCount: selection.appCount,
    categoryCount: selection.categoryCount,
  );
}
