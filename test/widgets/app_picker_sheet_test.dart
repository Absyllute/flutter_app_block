import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _alpha = 'com.test.alpha';
const _beta = 'com.test.beta';
const _gamma = 'com.test.gamma';

const _apps = [
  InstalledApp(name: 'Alpha', packageName: _alpha, isSystemApp: false),
  InstalledApp(name: 'Beta', packageName: _beta, isSystemApp: false),
  InstalledApp(name: 'Gamma', packageName: _gamma, isSystemApp: false),
];

/// Remembers what the sheet returned, and whether it has closed yet.
class _Outcome {
  AppSelection? result;
  bool finished = false;
}

/// Opens the sheet from a button, like a real app would.
Future<_Outcome> _open(
  WidgetTester tester, {
  AppSelection? initial,
  AppPickerLabels labels = const AppPickerLabels(),
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final outcome = _Outcome();

  await tester.pumpWidget(
    MaterialApp(
      themeMode: themeMode,
      theme: ThemeData(),
      darkTheme: ThemeData.dark(),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                outcome.result = await AppPickerSheet.show(
                  context,
                  apps: _apps,
                  initialSelection: initial,
                  labels: labels,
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

void main() {
  testWidgets('shows every app', (tester) async {
    await _open(tester);

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Gamma'), findsOneWidget);
  });

  testWidgets('works in dark theme too', (tester) async {
    await _open(tester, themeMode: ThemeMode.dark);

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('shows how many apps are ticked', (tester) async {
    await _open(tester);

    expect(find.text('0 selected'), findsOneWidget);

    await tester.tap(find.text('Alpha'));
    await tester.pump();

    expect(find.text('1 selected'), findsOneWidget);
  });

  testWidgets('the selected count text can be changed', (tester) async {
    await _open(
      tester,
      labels: AppPickerLabels(selectedCount: (count) => 'Picked $count'),
    );

    expect(find.text('Picked 0'), findsOneWidget);
  });

  testWidgets('search filters by name and ignores capital letters', (
    tester,
  ) async {
    await _open(tester);

    await tester.enterText(find.byType(TextField), 'BE');
    await tester.pump();

    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Gamma'), findsNothing);
  });

  testWidgets('the clear button empties the search', (tester) async {
    await _open(tester);

    expect(find.byIcon(Icons.close), findsNothing);

    await tester.enterText(find.byType(TextField), 'gam');
    await tester.pump();

    expect(find.text('Alpha'), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Gamma'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('shows a message when nothing matches', (tester) async {
    await _open(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();

    expect(find.text('No apps found'), findsOneWidget);
  });

  testWidgets('Done returns the ticked apps', (tester) async {
    final outcome = await _open(tester);

    await tester.tap(find.text('Alpha'));
    await tester.tap(find.text('Gamma'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(outcome.finished, true);
    expect(outcome.result, AppSelection.fromPackageNames([_alpha, _gamma]));
  });

  testWidgets('Done with nothing ticked returns an empty selection', (
    tester,
  ) async {
    final outcome = await _open(tester);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(outcome.finished, true);
    expect(outcome.result, AppSelection.empty);
  });

  testWidgets('Cancel returns null', (tester) async {
    final outcome = await _open(tester);

    await tester.tap(find.text('Alpha'));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(outcome.finished, true);
    expect(outcome.result, isNull);
  });

  testWidgets('apps from the initial selection start ticked', (tester) async {
    final outcome = await _open(
      tester,
      initial: AppSelection.fromPackageNames([_beta]),
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(outcome.result, AppSelection.fromPackageNames([_beta]));
  });

  testWidgets('tapping a ticked app unticks it', (tester) async {
    final outcome = await _open(
      tester,
      initial: AppSelection.fromPackageNames([_alpha]),
    );

    await tester.tap(find.text('Alpha'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(outcome.result, AppSelection.empty);
  });

  testWidgets('ticks are kept while searching', (tester) async {
    final outcome = await _open(tester);

    await tester.tap(find.text('Alpha'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'gam');
    await tester.pump();
    await tester.tap(find.text('Gamma'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(outcome.result, AppSelection.fromPackageNames([_alpha, _gamma]));
  });

  testWidgets('custom labels are used', (tester) async {
    final outcome = await _open(
      tester,
      labels: const AppPickerLabels(title: 'Pick one', done: 'OK'),
    );

    expect(find.text('Pick one'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(outcome.finished, true);
  });
}
