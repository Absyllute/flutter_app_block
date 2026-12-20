
import 'flutter_app_block_platform_interface.dart';

class FlutterAppBlock {
  Future<String?> getPlatformVersion() {
    return FlutterAppBlockPlatform.instance.getPlatformVersion();
  }
}
