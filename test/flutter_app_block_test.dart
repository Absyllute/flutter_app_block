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

  bool? lastShowSystemApps;
  bool? lastIncludeIcons;
  int? lastIconSize;

  @override
  Future<List<InstalledApp>> getInstalledApps({
    required bool showSystemApps,
    required bool includeIcons,
    required int iconSize,
  }) async {
    lastShowSystemApps = showSystemApps;
    lastIncludeIcons = includeIcons;
    lastIconSize = iconSize;
    return const [
      InstalledApp(
        name: 'Chat',
        packageName: 'com.example.chat',
        isSystemApp: false,
      ),
    ];
  }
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

  group('getInstalledApps', () {
    test('hides system apps and includes icons by default', () async {
      final mock = MockFlutterAppBlockPlatform();
      FlutterAppBlockPlatform.instance = mock;

      final apps = await AppBlocker.instance.getInstalledApps();

      expect(apps.single.packageName, 'com.example.chat');
      expect(mock.lastShowSystemApps, false);
      expect(mock.lastIncludeIcons, true);
      expect(mock.lastIconSize, 96);
    });

    test('passes the options through', () async {
      final mock = MockFlutterAppBlockPlatform();
      FlutterAppBlockPlatform.instance = mock;

      await AppBlocker.instance.getInstalledApps(
        showSystemApps: true,
        includeIcons: false,
        iconSize: 64,
      );

      expect(mock.lastShowSystemApps, true);
      expect(mock.lastIncludeIcons, false);
      expect(mock.lastIconSize, 64);
    });

    test('rejects icon sizes that are too small or too big', () {
      FlutterAppBlockPlatform.instance = MockFlutterAppBlockPlatform();

      expect(
        AppBlocker.instance.getInstalledApps(iconSize: 8),
        throwsArgumentError,
      );
      expect(
        AppBlocker.instance.getInstalledApps(iconSize: 1000),
        throwsArgumentError,
      );
    });
  });
}
