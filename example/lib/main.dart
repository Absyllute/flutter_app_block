import 'dart:typed_data';

import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:material_ui/material_ui.dart';

import 'custom_blocker.dart';

void main() {
  // Needed because we talk to the plugin before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  AppBlocker.instance.setBlockerScreen(blockerMain);
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  static const _seed = Color(0xFF6750A4);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AppBlocker example',
      debugShowCheckedModeBanner: false,
      // Follows the phone's light / dark setting.
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: ExampleApp._seed),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: ExampleApp._seed,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _platform = '';

  PermissionState? _permission;
  String? _permissionError;

  List<InstalledApp> _apps = const [];
  bool _showSystemApps = false;
  bool _loadingApps = true;
  String? _appsError;

  AppSelection _selection = AppSelection.empty;

  @override
  void initState() {
    super.initState();
    _loadPlatform();
    _check();
    _loadApps();

    // After the first frame, load the shared app list and decode its icons,
    // so the first tap on "Choose apps" is smooth.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppBlocker.instance.preloadInstalledApps(context: context);
    });
  }

  Future<void> _loadPlatform() async {
    String name;
    try {
      name = await AppBlocker.instance.getPlatformVersion() ?? '';
    } catch (_) {
      name = '';
    }
    if (!mounted) return;
    setState(() => _platform = name);
  }

  Future<void> _check() => _runPermission(AppBlocker.instance.checkPermission);

  Future<void> _request() =>
      _runPermission(AppBlocker.instance.requestPermission);

  Future<void> _runPermission(Future<PermissionState> Function() action) async {
    try {
      final state = await action();
      if (!mounted) return;
      setState(() {
        _permission = state;
        _permissionError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _permissionError = '$e');
    }
  }

  Future<void> _loadApps() async {
    setState(() {
      _loadingApps = true;
      _appsError = null;
    });
    try {
      final apps = await AppBlocker.instance.getInstalledApps(
        showSystemApps: _showSystemApps,
      );
      if (!mounted) return;
      setState(() {
        _apps = apps;
        _loadingApps = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _appsError = '$e';
        _loadingApps = false;
      });
    }
  }

  Future<void> _pick() async {
    try {
      final selection = await AppBlocker.instance.openAppPicker(
        context,
        initialSelection: _selection,
        showSystemApps: _showSystemApps,
      );
      if (selection == null || !mounted) return; // cancelled
      setState(() => _selection = selection);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _runBlocking(Future<void> Function() action) async {
    String message;
    try {
      await action();
      final blocking = await AppBlocker.instance.isBlocking();
      message = blocking ? 'Blocking is on' : 'Nothing is blocked';
    } catch (e) {
      message = '$e';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      // One scroll view for the whole page.
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('AppBlocker')),

          // Cards and the header of the app list.
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_platform.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12, left: 4),
                      child: Text(
                        'Running on $_platform',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  _PermissionCard(
                    state: _permission,
                    error: _permissionError,
                    onCheck: _check,
                    onRequest: _request,
                  ),
                  const SizedBox(height: 12),
                  _SelectionCard(
                    selection: _selection,
                    apps: _apps,
                    onPick: _pick,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _selection.isEmpty
                            ? null
                            : () => _runBlocking(
                                () => AppBlocker.instance.block(_selection),
                              ),
                        icon: const Icon(Icons.block),
                        label: const Text('Block selected'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _runBlocking(AppBlocker.instance.unblock),
                        icon: const Icon(Icons.lock_open),
                        label: const Text('Unblock all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Text(
                            'Installed apps (${_apps.length})',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ),
                      FilterChip(
                        label: const Text('System apps'),
                        selected: _showSystemApps,
                        onSelected: (value) {
                          setState(() => _showSystemApps = value);
                          _loadApps();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),

          // The app list. "builder" only creates the rows you can see.
          if (_loadingApps && _apps.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (_appsError != null)
            SliverToBoxAdapter(child: _Message('Error: $_appsError'))
          else if (_apps.isEmpty)
            const SliverToBoxAdapter(
              child: _Message('No apps (this is normal on iOS)'),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              sliver: SliverList.builder(
                itemCount: _apps.length,
                itemBuilder: (context, index) {
                  final app = _apps[index];
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: _AppIcon(icon: app.icon),
                    title: Text(app.name),
                    subtitle: Text(
                      app.packageName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: app.isSystemApp
                        ? Text(
                            'System',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          )
                        : null,
                  );
                },
              ),
            ),

          SliverToBoxAdapter(child: SizedBox(height: bottomInset + 24)),
        ],
      ),
    );
  }
}

/// Says whether blocking is allowed, with the two permission buttons.
class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.state,
    required this.error,
    required this.onCheck,
    required this.onRequest,
  });

  final PermissionState? state;
  final String? error;
  final VoidCallback onCheck;
  final VoidCallback onRequest;

  static String _name(PermissionRequirement requirement) {
    return switch (requirement) {
      PermissionRequirement.accessibility => 'Accessibility service',
      PermissionRequirement.familyControls => 'Screen Time access',
      PermissionRequirement.notifications => 'Notifications',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = state;

    final IconData icon;
    final String title;
    final String subtitle;
    final Color background;
    final Color foreground;

    if (error != null) {
      icon = Icons.error_outline;
      title = 'Something went wrong';
      subtitle = error!;
      background = scheme.errorContainer;
      foreground = scheme.onErrorContainer;
    } else if (current == null) {
      icon = Icons.hourglass_empty;
      title = 'Checking permission';
      subtitle = 'One moment...';
      background = scheme.surfaceContainerHighest;
      foreground = scheme.onSurfaceVariant;
    } else if (current.isGranted) {
      icon = Icons.check_circle_outline;
      title = 'Ready to block';
      subtitle = 'All permissions are allowed.';
      background = scheme.primaryContainer;
      foreground = scheme.onPrimaryContainer;
    } else {
      icon = Icons.lock_outline;
      title = 'Permission needed';
      subtitle = current.missing.isEmpty
          ? 'Not allowed yet.'
          : 'Missing: ${current.missing.map(_name).join(', ')}';
      background = scheme.tertiaryContainer;
      foreground = scheme.onTertiaryContainer;
    }

    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: foreground),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Wrap keeps each button on one line and only moves a button to
            // the next row when there is really no room.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onRequest,
                  icon: const Icon(Icons.lock_open),
                  label: const Text('Request permission'),
                ),
                OutlinedButton.icon(
                  onPressed: onCheck,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Check'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows what the user picked, and opens the picker.
class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    required this.selection,
    required this.apps,
    required this.onPick,
  });

  final AppSelection selection;
  final List<InstalledApp> apps;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Look up readable names. Fall back to the package name if the app isn't
    // in the current list (for example when system apps are hidden).
    final names = {for (final app in apps) app.packageName: app.name};
    final picked = selection.packageNames
        .map((packageName) => names[packageName] ?? packageName)
        .toList();

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selected apps', style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              selection.isEmpty
                  ? 'Nothing selected yet.'
                  : '${selection.appCount} '
                        '${selection.appCount == 1 ? 'app' : 'apps'}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (picked.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final name in picked) Chip(label: Text(name))],
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onPick,
              icon: const Icon(Icons.apps),
              label: Text(selection.isEmpty ? 'Choose apps' : 'Change apps'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon({required this.icon});

  final Uint8List? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = icon;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox.square(
        dimension: 40,
        child: bytes == null
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(Icons.apps, color: scheme.onSurfaceVariant),
              )
            : Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
