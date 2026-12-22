import 'dart:async';

import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _old = InstalledApp(
  name: 'Old',
  packageName: 'com.test.old',
  isSystemApp: false,
);
const _new = InstalledApp(
  name: 'New',
  packageName: 'com.test.new',
  isSystemApp: false,
);

class _Outcome {
  AppSelection? result;
}

// The spinner never stops moving, so pumpAndSettle() would time out.
Future<void> _wait(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// Shows a button that opens the sheet, and taps it.
Future<_Outcome> _open(
  WidgetTester tester, {
  List<InstalledApp>? apps,
  required Future<List<InstalledApp>> appsFuture,
  AppSelection? initial,
}) async {
  final outcome = _Outcome();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              outcome.result = await AppPickerSheet.show(
                context,
                apps: apps,
                appsFuture: appsFuture,
                initialSelection: initial,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _wait(tester);
  return outcome;
}

void main() {
  testWidgets('shows a spinner until the apps arrive', (tester) async {
    final loading = Completer<List<InstalledApp>>();

    await _open(tester, appsFuture: loading.future);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    loading.complete([_new]);
    await _wait(tester);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('shows a message when loading fails', (tester) async {
    final loading = Completer<List<InstalledApp>>();

    await _open(tester, appsFuture: loading.future);

    loading.completeError(Exception('boom'));
    await _wait(tester);

    expect(find.text('Could not load apps'), findsOneWidget);
  });

  testWidgets('shows saved apps at once, then replaces them', (tester) async {
    final loading = Completer<List<InstalledApp>>();

    await _open(tester, apps: [_old], appsFuture: loading.future);
    expect(find.text('Old'), findsOneWidget);

    loading.complete([_new]);
    await _wait(tester);

    expect(find.text('Old'), findsNothing);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('keeps saved apps when loading fails', (tester) async {
    final loading = Completer<List<InstalledApp>>();

    await _open(tester, apps: [_old], appsFuture: loading.future);

    loading.completeError(Exception('boom'));
    await _wait(tester);

    expect(find.text('Old'), findsOneWidget);
    expect(find.text('Could not load apps'), findsNothing);
  });

  testWidgets('Done works while still loading', (tester) async {
    final loading = Completer<List<InstalledApp>>();

    final initial = AppSelection.fromPackageNames(['com.test.old']);
    final outcome = await _open(
      tester,
      appsFuture: loading.future,
      initial: initial,
    );

    await tester.tap(find.text('Done'));
    await _wait(tester);

    expect(outcome.result, initial);
  });
}
