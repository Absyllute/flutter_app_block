import 'package:material_ui/material_ui.dart';

import '../blocker_actions.dart';
import '../models/blocked_app.dart';

/// The block screen. Works like a [Scaffold], but every part is optional:
/// leave [body] out to get the default screen.
class BlockerScaffold extends StatelessWidget {
  const BlockerScaffold({
    super.key,
    required this.app,
    required this.actions,
    this.title = 'App blocked',
    this.message,
    this.closeLabel = 'Close',
    this.appBar,
    this.body,
    this.backgroundColor,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  final BlockedApp app;
  final BlockerActions actions;

  // These three only change the default screen.
  final String title;
  final String? message;
  final String closeLabel;

  // These work like they do on a normal Scaffold.
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      backgroundColor: backgroundColor,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: body ?? _defaultBody(context),
    );
  }

  Widget _defaultBody(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Center(
        // Scrolls on very small screens or with very large text.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlockedAppIcon(app, size: 96),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                message ?? '${app.name} is blocked right now.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: actions.closeBlockedApp,
                child: Text(closeLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The blocked app's icon with rounded corners, or a plain placeholder.
class BlockedAppIcon extends StatelessWidget {
  const BlockedAppIcon(this.app, {super.key, this.size = 64});

  final BlockedApp app;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = app.icon;

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      child: SizedBox.square(
        dimension: size,
        child: bytes == null
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(
                  Icons.apps,
                  size: size / 2,
                  color: scheme.onSurfaceVariant,
                ),
              )
            : Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
      ),
    );
  }
}
