import 'package:material_ui/material_ui.dart';
import 'package:flutter_app_block/flutter_app_block.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _platformVersion = 'Unknown';
  String _permission = 'Not checked yet';

  List<InstalledApp> _apps = const [];
  bool _showSystemApps = false;
  bool _loadingApps = false;
  String? _appsError;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _loadApps();
  }

  Future<void> _loadVersion() async {
    String version;
    try {
      version = await AppBlocker.instance.getPlatformVersion() ?? 'Unknown';
    } catch (e) {
      version = 'Failed: $e';
    }
    if (!mounted) return;
    setState(() => _platformVersion = version);
  }

  Future<void> _check() => _runPermission(AppBlocker.instance.checkPermission);

  Future<void> _request() =>
      _runPermission(AppBlocker.instance.requestPermission);

  /// Runs a permission call and shows the result (or the error) on screen.
  Future<void> _runPermission(Future<PermissionState> Function() action) async {
    String text;
    try {
      text = (await action()).toString();
    } catch (e) {
      text = 'Error: $e';
    }
    if (!mounted) return;
    setState(() => _permission = text);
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('AppBlocker example')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Running on: $_platformVersion',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(_permission, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _check,
                          child: const Text('Check permission'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _request,
                          child: const Text('Request permission'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Show system apps'),
              subtitle: Text('${_apps.length} apps'),
              value: _showSystemApps,
              onChanged: (value) {
                setState(() => _showSystemApps = value);
                _loadApps();
              },
            ),
            Expanded(child: _buildAppList()),
          ],
        ),
      ),
    );
  }

  Widget _buildAppList() {
    if (_loadingApps) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_appsError != null) {
      return Center(child: Text('Error: $_appsError'));
    }
    if (_apps.isEmpty) {
      return const Center(child: Text('No apps (this is normal on iOS)'));
    }
    return ListView.builder(
      itemCount: _apps.length,
      itemBuilder: (context, index) {
        final app = _apps[index];
        final icon = app.icon;
        return ListTile(
          leading: icon == null
              ? const Icon(Icons.apps)
              : Image.memory(icon, width: 40, height: 40),
          title: Text(app.name),
          subtitle: Text(app.packageName),
          trailing: app.isSystemApp ? const Chip(label: Text('system')) : null,
        );
      },
    );
  }
}
