import 'package:flutter/foundation.dart';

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
  Future<String?> getPlatformVersion() async {
    return _hostApi.getPlatformVersion();
  }
}
