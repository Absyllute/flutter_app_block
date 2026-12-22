import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Actions implements BlockerActions {
  int closed = 0;

  @override
  Future<void> closeBlockedApp() async => closed++;
  @override
  Future<void> openBlocker() async {}
  @override
  Future<void> removeOverlay() async {}
  @override
  Future<void> stopBlocking() async {}
}

const _app = BlockedApp(name: 'Chat', packageName: 'com.test.chat');

void main() {
  late _Actions actions;

  setUp(() => actions = _Actions());

  Future<void> show(WidgetTester tester, Widget screen) =>
      tester.pumpWidget(MaterialApp(home: screen));

  testWidgets('has a default screen', (tester) async {
    await show(tester, BlockerScaffold(app: _app, actions: actions));

    expect(find.text('App blocked'), findsOneWidget);
    expect(find.text('Chat is blocked right now.'), findsOneWidget);
    expect(find.byIcon(Icons.apps), findsOneWidget);
  });

  testWidgets('Close calls the action', (tester) async {
    await show(tester, BlockerScaffold(app: _app, actions: actions));
    await tester.tap(find.text('Close'));

    expect(actions.closed, 1);
  });

  testWidgets('texts can be changed', (tester) async {
    await show(
      tester,
      BlockerScaffold(
        app: _app,
        actions: actions,
        title: 'Focus',
        message: 'Later!',
        closeLabel: 'Go back',
      ),
    );

    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Later!'), findsOneWidget);
    expect(find.text('Go back'), findsOneWidget);
  });

  testWidgets('a custom body replaces the default', (tester) async {
    await show(
      tester,
      BlockerScaffold(app: _app, actions: actions, body: const Text('Mine')),
    );

    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('App blocked'), findsNothing);
  });
}
