import 'package:flutter_app_block/flutter_app_block_pigeon.dart';
import 'package:flutter_app_block/src/messages.g.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pretends to be the native side and always answers '42'.
class FakeHostApi extends FlutterAppBlockPluginApi {
  @override
  Future<String> getPlatformVersion() async => '42';
}

void main() {
  test('getPlatformVersion returns what the host api returns', () async {
    final platform = PigeonFlutterAppBlock(api: FakeHostApi());

    expect(await platform.getPlatformVersion(), '42');
  });
}
