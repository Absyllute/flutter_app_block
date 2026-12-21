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

  @override
  void initState() {
    super.initState();
    _loadVersion();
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

  Future<void> _check() async {
    await _run(() => AppBlocker.instance.checkPermission());
  }

  Future<void> _request() async {
    await _run(() => AppBlocker.instance.requestPermission());
  }

  /// Runs a permission call and shows the result (or the error) on screen.
  Future<void> _run(Future<PermissionState> Function() action) async {
    String text;
    try {
      text = (await action()).toString();
    } catch (e) {
      text = 'Error: $e';
    }
    if (!mounted) return;
    setState(() => _permission = text);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('AppBlocker example')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Running on: $_platformVersion',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text(_permission, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _check,
                child: const Text('Check permission'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _request,
                child: const Text('Request permission'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
