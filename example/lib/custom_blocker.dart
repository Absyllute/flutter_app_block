import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF6750A4);

/// Android starts this on its own to draw the block screen.
/// It must be a top-level function, and the pragma stops release builds
/// from removing it.
@pragma('vm:entry-point')
void blockerMain() => runBlockerScreen(
  (context, app, actions) => BlockerScaffold(
    app: app,
    actions: actions,
    // "body" replaces the default content with our own.
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlockedAppIcon(app, size: 96),
              const SizedBox(height: 24),
              Text(
                'Not now!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text('${app.name} is blocked.', textAlign: TextAlign.center),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: actions.closeBlockedApp,
                child: const Text('Close app'),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: actions.openBlocker,
                child: const Text('Open blocker'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: actions.removeOverlay,
                child: const Text('Remove overlay'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: actions.stopBlocking,
                child: const Text('Unblock this app'),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
  theme: ThemeData(colorSchemeSeed: _seed),
  darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
);
