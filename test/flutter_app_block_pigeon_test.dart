import 'dart:typed_data';

import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/flutter_app_block_pigeon.dart';
import 'package:flutter_app_block/src/messages.g.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pretends to be the native side and gives whatever answers we set.
class FakeHostApi extends FlutterAppBlockPluginApi {
  PermissionStateDto checkResult = PermissionStateDto(
    status: PermissionStatusDto.granted,
    missing: [],
  );

  PermissionStateDto requestResult = PermissionStateDto(
    status: PermissionStatusDto.granted,
    missing: [],
  );

  @override
  Future<String> getPlatformVersion() async => '42';

  @override
  Future<PermissionStateDto> checkPermission() async => checkResult;

  @override
  Future<PermissionStateDto> requestPermission() async => requestResult;

  List<InstalledAppDto?> appsResult = [];
  bool? lastIncludeSystemApps;
  bool? lastIncludeIcons;
  int? lastIconSizePx;

  @override
  Future<List<InstalledAppDto?>> getInstalledApps(
    bool includeSystemApps,
    bool includeIcons,
    int iconSizePx,
  ) async {
    lastIncludeSystemApps = includeSystemApps;
    lastIncludeIcons = includeIcons;
    lastIconSizePx = iconSizePx;
    return appsResult;
  }

  AppSelectionDto? pickResult;
  AppSelectionDto? lastPickInitial;

  @override
  Future<AppSelectionDto?> pickAppsNative(AppSelectionDto? initial) async {
    lastPickInitial = initial;
    return pickResult;
  }
}

void main() {
  late FakeHostApi fake;
  late PigeonFlutterAppBlock platform;

  setUp(() {
    fake = FakeHostApi();
    platform = PigeonFlutterAppBlock(api: fake);
  });

  test('getPlatformVersion returns what the host api returns', () async {
    expect(await platform.getPlatformVersion(), '42');
  });

  group('checkPermission', () {
    test('maps a granted result', () async {
      final state = await platform.checkPermission();

      expect(state.status, PermissionStatus.granted);
      expect(state.missing, isEmpty);
    });

    test('maps every status', () async {
      final expected = {
        PermissionStatusDto.granted: PermissionStatus.granted,
        PermissionStatusDto.denied: PermissionStatus.denied,
        PermissionStatusDto.restricted: PermissionStatus.restricted,
        PermissionStatusDto.notDetermined: PermissionStatus.notDetermined,
      };

      for (final entry in expected.entries) {
        fake.checkResult = PermissionStateDto(status: entry.key, missing: []);

        final state = await platform.checkPermission();

        expect(state.status, entry.value);
      }
    });

    test('maps every missing requirement', () async {
      fake.checkResult = PermissionStateDto(
        status: PermissionStatusDto.denied,
        missing: [
          PermissionRequirementDto.familyControls,
          PermissionRequirementDto.accessibility,
          PermissionRequirementDto.notifications,
        ],
      );

      final state = await platform.checkPermission();

      expect(state.missing, [
        PermissionRequirement.familyControls,
        PermissionRequirement.accessibility,
        PermissionRequirement.notifications,
      ]);
    });

    test('ignores null entries in the missing list', () async {
      fake.checkResult = PermissionStateDto(
        status: PermissionStatusDto.denied,
        missing: [null, PermissionRequirementDto.notifications, null],
      );

      final state = await platform.checkPermission();

      expect(state.missing, [PermissionRequirement.notifications]);
    });
  });

  group('requestPermission', () {
    test('maps the result after asking', () async {
      fake.requestResult = PermissionStateDto(
        status: PermissionStatusDto.denied,
        missing: [PermissionRequirementDto.accessibility],
      );

      final state = await platform.requestPermission();

      expect(state.isGranted, false);
      expect(state.missing, [PermissionRequirement.accessibility]);
    });
  });

  group('getInstalledApps', () {
    test('maps every field', () async {
      fake.appsResult = [
        InstalledAppDto(
          name: 'Chat',
          packageName: 'com.example.chat',
          isSystemApp: true,
          icon: Uint8List.fromList([9, 8]),
        ),
      ];

      final apps = await platform.getInstalledApps(
        showSystemApps: true,
        includeIcons: true,
        iconSize: 96,
      );

      expect(apps.single.name, 'Chat');
      expect(apps.single.packageName, 'com.example.chat');
      expect(apps.single.isSystemApp, true);
      expect(apps.single.icon, Uint8List.fromList([9, 8]));
    });

    test('ignores null entries', () async {
      fake.appsResult = [
        null,
        InstalledAppDto(
          name: 'Chat',
          packageName: 'com.example.chat',
          isSystemApp: false,
        ),
        null,
      ];

      final apps = await platform.getInstalledApps(
        showSystemApps: false,
        includeIcons: false,
        iconSize: 96,
      );

      expect(apps, hasLength(1));
      expect(apps.single.icon, isNull);
    });

    test('passes the options to the host api', () async {
      await platform.getInstalledApps(
        showSystemApps: true,
        includeIcons: false,
        iconSize: 128,
      );

      expect(fake.lastIncludeSystemApps, true);
      expect(fake.lastIncludeIcons, false);
      expect(fake.lastIconSizePx, 128);
    });
  });

  group('pickAppsNative', () {
    test('returns null when the user cancelled', () async {
      fake.pickResult = null;

      expect(await platform.pickAppsNative(), isNull);
    });

    test('maps the chosen apps', () async {
      fake.pickResult = AppSelectionDto(
        encoded: 'ios:abc',
        appCount: 2,
        categoryCount: 1,
      );

      final selection = await platform.pickAppsNative();

      expect(
        selection,
        const AppSelection(encoded: 'ios:abc', appCount: 2, categoryCount: 1),
      );
    });

    test('sends the initial selection to the host', () async {
      await platform.pickAppsNative(
        initial: const AppSelection(
          encoded: 'ios:xyz',
          appCount: 3,
          categoryCount: 0,
        ),
      );

      expect(fake.lastPickInitial?.encoded, 'ios:xyz');
      expect(fake.lastPickInitial?.appCount, 3);
    });

    test('sends nothing when there is no initial selection', () async {
      await platform.pickAppsNative();

      expect(fake.lastPickInitial, isNull);
    });
  });
}
