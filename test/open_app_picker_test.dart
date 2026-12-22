import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/flutter_app_block_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

const _alpha = 'com.test.alpha';
const _beta = 'com.test.beta';

/// A fake platform that records what it was asked, so we can test without a phone.
class _FakePlatform extends FlutterAppBlockPlatform
    with MockPlatformInterfaceMixin {
  final apps = const [
    InstalledApp(name: 'Alpha', packageName: _alpha, isSystemApp: false),
    InstalledApp(name: 'Beta', packageName: _beta, isSystemApp: false),
    InstalledApp(
      name: 'Settings',
      packageName: 'com.test.settings',
      isSystemApp: true,
    ),
  ];

  int loadCalls = 0;

  int nativeCalls = 0;
  AppSelection? nativeResult;
  AppSelection? lastNativeInitial;

  @override
  Future<List<InstalledApp>> getInstalledApps({
    required bool showSystemApps,
    required bool includeIcons,
    required int iconSize,
  }) async {
    loadCalls++;
    return apps;
  }

  @override
  Future<AppSelection?> pickAppsNative({AppSelection? initial}) async {
    nativeCalls++;
    lastNativeInitial = initial;
    return nativeResult;
  }
}

class _Outcome {
  AppSelection? result;
  bool finished = false;
}

/// Shows a button that calls openAppPicker, taps it and waits.
Future<_Outcome> _tapOpen(
  WidgetTester tester, {
  AppSelection? initial,
  bool showSystemApps = false,
}) async {
  final outcome = _Outcome();

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                outcome.result = await AppBlocker.instance.openAppPicker(
                  context,
                  initialSelection: initial,
                  showSystemApps: showSystemApps,
                );
                outcome.finished = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return outcome;
}

/// Pretends the phone is an iPhone while [body] runs.
Future<void> _asIOS(Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

void main() {
  late FlutterAppBlockPlatform original;
  late _FakePlatform fake;

  setUp(() {
    original = FlutterAppBlockPlatform.instance;
    fake = _FakePlatform();
    FlutterAppBlockPlatform.instance = fake;
    // Forget the list saved by the previous test.
    AppBlocker.instance.clearInstalledAppsCache();
  });

  tearDown(() {
    FlutterAppBlockPlatform.instance = original;
  });

  group('on Android', () {
    testWidgets('shows the Flutter picker and returns the choice', (
      tester,
    ) async {
      final outcome = await _tapOpen(tester);

      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);

      await tester.tap(find.text('Beta'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(outcome.finished, true);
      expect(outcome.result, AppSelection.fromPackageNames([_beta]));
      expect(fake.nativeCalls, 0);
    });

    testWidgets('hides system apps unless asked', (tester) async {
      await _tapOpen(tester);
      expect(find.text('Settings'), findsNothing);
    });

    testWidgets('can include system apps', (tester) async {
      await _tapOpen(tester, showSystemApps: true);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Cancel returns null', (tester) async {
      final outcome = await _tapOpen(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(outcome.finished, true);
      expect(outcome.result, isNull);
    });

    testWidgets('the initial selection starts ticked', (tester) async {
      final outcome = await _tapOpen(
        tester,
        initial: AppSelection.fromPackageNames([_alpha]),
      );

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(outcome.result, AppSelection.fromPackageNames([_alpha]));
    });
  });

  group('on iOS', () {
    testWidgets('uses the native picker and shows no Flutter sheet', (
      tester,
    ) async {
      await _asIOS(() async {
        fake.nativeResult = const AppSelection(
          encoded: 'ios:abc',
          appCount: 2,
          categoryCount: 1,
        );

        final outcome = await _tapOpen(tester);

        expect(outcome.finished, true);
        expect(outcome.result, fake.nativeResult);
        expect(fake.nativeCalls, 1);
        expect(fake.loadCalls, 0);
        expect(find.text('Choose apps'), findsNothing);
      });
    });

    testWidgets('passes the initial selection to the native picker', (
      tester,
    ) async {
      await _asIOS(() async {
        const initial = AppSelection(
          encoded: 'ios:old',
          appCount: 1,
          categoryCount: 0,
        );

        await _tapOpen(tester, initial: initial);

        expect(fake.lastNativeInitial, initial);
      });
    });

    testWidgets('returns null when the user cancels', (tester) async {
      await _asIOS(() async {
        fake.nativeResult = null;

        final outcome = await _tapOpen(tester);

        expect(outcome.finished, true);
        expect(outcome.result, isNull);
      });
    });
  });
}
