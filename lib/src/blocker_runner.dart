import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'blocker_actions.dart';
import 'models/blocked_app.dart';
import 'widgets/blocker_scaffold.dart';

/// Builds your block screen.
typedef BlockerBuilder = Widget Function(
  BuildContext context,
  BlockedApp app,
  BlockerActions actions,
);

/// Call this from your block screen's entry point.
void runBlockerScreen(
  BlockerBuilder builder, {
  ThemeData? theme,
  ThemeData? darkTheme,
}) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BlockerHost(builder: builder, theme: theme, darkTheme: darkTheme));
}

/// The screen used when the developer doesn't set their own.
@pragma('vm:entry-point')
void defaultBlockerScreen() => runBlockerScreen(
  (context, app, actions) => BlockerScaffold(app: app, actions: actions),
);

const _channel = MethodChannel('flutter_app_block/blocker');

/// Asks Android which app is blocked and shows your screen for it.
class BlockerHost extends StatefulWidget {
  const BlockerHost({
    super.key,
    required this.builder,
    this.theme,
    this.darkTheme,
  });

  final BlockerBuilder builder;
  final ThemeData? theme;
  final ThemeData? darkTheme;

  @override
  State<BlockerHost> createState() => _BlockerHostState();
}

class _BlockerHostState extends State<BlockerHost> {
  BlockedApp? _app;

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'show') _show(call.arguments as Map?);
    });
    // The app may have been blocked before this screen finished starting.
    _channel.invokeMethod<Map<Object?, Object?>>('ready').then(_show);
  }

  void _show(Map<Object?, Object?>? data) {
    if (!mounted) return;
    setState(() {
      _app = data == null
          ? null
          : BlockedApp(
              name: data['name']! as String,
              packageName: data['packageName']! as String,
              icon: data['icon'] as Uint8List?,
            );
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = _app;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: widget.theme ?? ThemeData(colorSchemeSeed: Colors.deepPurple),
      darkTheme:
          widget.darkTheme ??
          ThemeData(
            colorSchemeSeed: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
      home: app == null
          ? const Scaffold()
          : KeyedSubtree(
              // A different app starts with a fresh screen.
              key: ValueKey(app.packageName),
              child: Builder(
                builder: (context) =>
                    widget.builder(context, app, const _ChannelActions()),
              ),
            ),
    );
  }
}

/// Sends button presses to Android.
class _ChannelActions implements BlockerActions {
  const _ChannelActions();

  @override
  Future<void> closeBlockedApp() => _channel.invokeMethod('closeBlockedApp');
  @override
  Future<void> openBlocker() => _channel.invokeMethod('openBlocker');
  @override
  Future<void> removeOverlay() => _channel.invokeMethod('removeOverlay');
  @override
  Future<void> stopBlocking() => _channel.invokeMethod('stopBlocking');
}
