import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:flutter_app_block/src/widgets/app_picker_host.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const chat = InstalledApp(
    name: 'Chat',
    packageName: 'com.example.chat',
    isSystemApp: false,
  );

  for (final style in AppPickerStyle.values) {
    testWidgets('a custom builder returns the choice ($style)', (tester) async {
      AppSelection? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showAppPicker(
                context,
                style: style,
                labels: const AppPickerLabels(),
                apps: const [chat],
                builder: (context, picker) => AppPickerScaffold(picker: picker),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chat'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(result?.packageNames, ['com.example.chat']);
    });
  }
}
