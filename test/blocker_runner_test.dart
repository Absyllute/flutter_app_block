import 'package:flutter/services.dart';
import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/src/blocker_runner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('flutter_app_block/blocker');

  testWidgets('shows the blocked app and sends actions', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      if (call.method != 'ready') return null;
      return {'name': 'Chat', 'packageName': 'com.test.chat'};
    });

    await tester.pumpWidget(
      BlockerHost(
        builder: (context, app, actions) =>
            BlockerScaffold(app: app, actions: actions),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));

    expect(find.text('Chat is blocked right now.'), findsOneWidget);
    expect(calls, ['ready', 'closeBlockedApp']);
  });
}
