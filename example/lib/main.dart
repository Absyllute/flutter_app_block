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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    String version;
    try {
      version = await AppBlocker.instance.getPlatformVersion() ?? 'Unknown';
    } catch (e) {
      version = 'Failed: $e';
    }
    if (!mounted) return;
    setState(() => _platformVersion = version);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('AppBlocker example')),
        body: Center(child: Text('Running on: $_platformVersion')),
      ),
    );
  }
}
