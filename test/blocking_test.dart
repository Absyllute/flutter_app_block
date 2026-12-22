import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/flutter_app_block_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Fake extends FlutterAppBlockPlatform with MockPlatformInterfaceMixin {
  final calls = <String>[];

  @override
  Future<void> block(AppSelection selection, {Duration? duration}) async {
    calls.add('block ${selection.packageNames} ${duration?.inMinutes}');
  }

  @override
  Future<void> unblock({AppSelection? selection}) async {
    calls.add('unblock ${selection?.packageNames}');
  }

  @override
  Future<void> setBlockerScreen(int callbackHandle) async {}

  @override
  Future<bool> isBlocking() async => true;
}

void main() {
  final blocker = AppBlocker.instance;
  final chat = AppSelection.fromPackageNames(['com.test.chat']);
  late FlutterAppBlockPlatform original;
  late _Fake fake;

  setUp(() {
    original = FlutterAppBlockPlatform.instance;
    fake = _Fake();
    FlutterAppBlockPlatform.instance = fake;
  });

  tearDown(() => FlutterAppBlockPlatform.instance = original);

  test('block passes the apps and duration on', () async {
    await blocker.block(chat, duration: const Duration(minutes: 5));
    expect(fake.calls, ['block [com.test.chat] 5']);
  });

  test('blocking nothing does nothing', () async {
    await blocker.block(AppSelection.empty);
    expect(fake.calls, isEmpty);
  });

  test('a zero duration is rejected', () async {
    await expectLater(
      blocker.block(chat, duration: Duration.zero),
      throwsArgumentError,
    );
  });

  test('an iOS selection is rejected on Android', () async {
    const ios = AppSelection(encoded: 'ios:x', appCount: 1, categoryCount: 0);
    await expectLater(blocker.block(ios), throwsArgumentError);
  });

  test('unblock with no selection means everything', () async {
    await blocker.unblock();
    expect(fake.calls, ['unblock null']);
  });

  test('unblocking an empty selection does nothing', () async {
    await blocker.unblock(selection: AppSelection.empty);
    expect(fake.calls, isEmpty);
  });

  test('isBlocking returns the platform answer', () async {
    expect(await blocker.isBlocking(), isTrue);
  });

  test('a block screen must be a top-level function', () async {
    await expectLater(blocker.setBlockerScreen(() {}), throwsArgumentError);
  });
}
