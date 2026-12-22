import 'package:material_ui/material_ui.dart';

import '../app_picker_controller.dart';
import '../models/app_selection.dart';
import '../models/installed_app.dart';
import 'app_picker_sheet.dart' show AppPickerLabels;

/// Builds an app picker design.
typedef AppPickerBuilder = Widget Function(
  BuildContext context,
  AppPickerController picker,
);

/// Creates the controller and rebuilds the design when it changes.
class AppPickerHost extends StatefulWidget {
  const AppPickerHost({
    super.key,
    required this.builder,
    required this.labels,
    this.apps,
    this.appsFuture,
    this.initialSelection,
  });

  final AppPickerBuilder builder;
  final AppPickerLabels labels;
  final List<InstalledApp>? apps;
  final Future<List<InstalledApp>>? appsFuture;
  final AppSelection? initialSelection;

  @override
  State<AppPickerHost> createState() => _AppPickerHostState();
}

class _AppPickerHostState extends State<AppPickerHost> {
  late final AppPickerController _picker;

  @override
  void initState() {
    super.initState();
    _picker = AppPickerController(
      apps: widget.apps,
      appsFuture: widget.appsFuture,
      initialSelection: widget.initialSelection,
      labels: widget.labels,
      onDone: (selection) => Navigator.of(context).pop(selection),
      onCancel: () => Navigator.of(context).pop(),
    );
  }

  @override
  void dispose() {
    _picker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _picker,
      builder: (context, _) => widget.builder(context, _picker),
    );
  }
}
