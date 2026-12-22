import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:material_ui/material_ui.dart';

/// Fake actions that only print, for previewing the block screen.
class _PreviewActions implements BlockerActions {
  @override
  Future<void> closeBlockedApp() async => debugPrint('close');
  @override
  Future<void> openBlocker() async => debugPrint('open blocker');
  @override
  Future<void> removeOverlay() async => debugPrint('remove overlay');
  @override
  Future<void> stopBlocking() async => debugPrint('stop blocking');
}

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF6750A4)),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF6750A4),
        brightness: Brightness.dark,
      ),
      home: BlockerScaffold(
        app: const BlockedApp(name: 'YouTube', packageName: 'preview'),
        actions: _PreviewActions(),
      ),
    ),
  );
}
