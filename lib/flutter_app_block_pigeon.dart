import 'package:flutter/foundation.dart';

import 'flutter_app_block_platform_interface.dart';
import 'src/messages.g.dart';
import 'src/models/permission_state.dart';

/// An implementation of [FlutterAppBlockPlatform] that uses Pigeon, for
/// non-web platforms.
class PigeonFlutterAppBlock extends FlutterAppBlockPlatform {
  /// Creates a new plugin implementation instance.
  PigeonFlutterAppBlock({@visibleForTesting FlutterAppBlockPluginApi? api})
    : _hostApi = api ?? FlutterAppBlockPluginApi();

  final FlutterAppBlockPluginApi _hostApi;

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
