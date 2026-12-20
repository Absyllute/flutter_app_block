import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/flutter_app_block_pigeon.dart';
import 'package:flutter_app_block/flutter_app_block_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// A fake platform that returns a fixed answer, so we can test without a phone.
class MockFlutterAppBlockPlatform
    with MockPlatformInterfaceMixin
    implements FlutterAppBlockPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final initialPlatform = FlutterAppBlockPlatform.instance;

  test('$PigeonFlutterAppBlock is the default instance', () {
    expect(initialPlatform, isInstanceOf<PigeonFlutterAppBlock>());
  });

  test('getPlatformVersion goes through the platform interface', () async {
    FlutterAppBlockPlatform.instance = MockFlutterAppBlockPlatform();

    expect(await AppBlocker.instance.getPlatformVersion(), '42');
  });
}
