import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/flutter_app_block_pigeon.dart';
import 'package:flutter_app_block/flutter_app_block_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// A fake platform that returns fixed answers, so we can test without a phone.
class MockFlutterAppBlockPlatform
    with MockPlatformInterfaceMixin
    implements FlutterAppBlockPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<PermissionState> checkPermission() =>
      Future.value(PermissionState.granted());

  @override
  Future<PermissionState> requestPermission() => Future.value(
    PermissionState(
      status: PermissionStatus.denied,
      missing: [PermissionRequirement.accessibility],
    ),
  );
}

void main() {
  final initialPlatform = FlutterAppBlockPlatform.instance;

  tearDown(() {
    // Put the real platform back so tests don't affect each other.
    FlutterAppBlockPlatform.instance = initialPlatform;
  });

  test('$PigeonFlutterAppBlock is the default instance', () {
    expect(initialPlatform, isInstanceOf<PigeonFlutterAppBlock>());
  });

  test('getPlatformVersion goes through the platform interface', () async {
    FlutterAppBlockPlatform.instance = MockFlutterAppBlockPlatform();

    expect(await AppBlocker.instance.getPlatformVersion(), '42');
  });

  test('checkPermission goes through the platform interface', () async {
    FlutterAppBlockPlatform.instance = MockFlutterAppBlockPlatform();

    final state = await AppBlocker.instance.checkPermission();

    expect(state.isGranted, true);
  });

  test('requestPermission goes through the platform interface', () async {
    FlutterAppBlockPlatform.instance = MockFlutterAppBlockPlatform();

    final state = await AppBlocker.instance.requestPermission();

    expect(state.isGranted, false);
    expect(state.missing, [PermissionRequirement.accessibility]);
  });
}
