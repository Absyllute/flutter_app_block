import 'dart:async';

import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/flutter_app_block_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

const _chat = InstalledApp(
  name: 'Chat',
  packageName: 'com.test.chat',
  isSystemApp: false,
);
const _settings = InstalledApp(
  name: 'Settings',
  packageName: 'com.test.settings',
  isSystemApp: true,
);

class _Fake extends FlutterAppBlockPlatform with MockPlatformInterfaceMixin {
  List<InstalledApp> apps = [_chat, _settings];
  Completer<List<InstalledApp>>? pending; // set it to hold a load open
  bool fail = false;
  int calls = 0;

  @override
  Future<List<InstalledApp>> getInstalledApps({
    required bool showSystemApps,
    required bool includeIcons,
    required int iconSize,
  }) async {
    calls++;
    if (fail) throw Exception('boom');
    return pending?.future ?? apps;
  }
}

void main() {
  final blocker = AppBlocker.instance;
  late FlutterAppBlockPlatform original;
  late _Fake fake;

  setUp(() {
    original = FlutterAppBlockPlatform.instance;
    fake = _Fake();
    FlutterAppBlockPlatform.instance = fake;
    blocker.clearInstalledAppsCache();
  });

  tearDown(() {
    FlutterAppBlockPlatform.instance = original;
    blocker.clearInstalledAppsCache();
  });

  test('loads once and filters system apps in Dart', () async {
    expect(await blocker.getInstalledApps(), [_chat]);
    expect(await blocker.getInstalledApps(showSystemApps: true), [
      _chat,
      _settings,
    ]);
    expect(fake.calls, 1);
  });

  test('calls at the same time share one load', () async {
    await Future.wait([blocker.getInstalledApps(), blocker.getInstalledApps()]);
    expect(fake.calls, 1);
  });

  test('other icon settings are not saved', () async {
    await blocker.getInstalledApps(iconSize: 64);
    await blocker.getInstalledApps(includeIcons: false);
    await blocker.getInstalledApps();
    expect(fake.calls, 3);
  });

  test('a failed load is not saved', () async {
    fake.fail = true;
    await expectLater(blocker.getInstalledApps(), throwsException);
    fake.fail = false;
    expect(await blocker.getInstalledApps(), [_chat]);
  });

  test('an empty list is not saved', () async {
    fake.apps = [];
    await blocker.getInstalledApps();
    await blocker.getInstalledApps();
    expect(fake.calls, 2);
  });

  test('the saved list cannot be changed', () async {
    final apps = await blocker.getInstalledApps();
    expect(() => apps.clear(), throwsUnsupportedError);
  });

  test('refresh starts a new load, and the newest one wins', () async {
    final first = fake.pending = Completer();
    final oldLoad = blocker.getInstalledApps(showSystemApps: true);
    final second = fake.pending = Completer();
    final newLoad = blocker.getInstalledApps(refresh: true);

    second.complete([_settings]);
    await newLoad;
    first.complete([_chat]);
    await oldLoad;

    expect(await blocker.getInstalledApps(showSystemApps: true), [_settings]);
    expect(fake.calls, 2);
  });

  test('clear forgets a load that is still running', () async {
    final first = fake.pending = Completer();
    final oldLoad = blocker.getInstalledApps();
    blocker.clearInstalledAppsCache();
    first.complete([_chat]);
    await oldLoad;

    fake.pending = null;
    await blocker.getInstalledApps();
    expect(fake.calls, 2);
  });

  test('preload fills the saved list', () async {
    await blocker.preloadInstalledApps();
    await blocker.getInstalledApps();
    expect(fake.calls, 1);
  });

  test('preload does not throw', () async {
    fake.fail = true;
    await blocker.preloadInstalledApps();
  });
}
