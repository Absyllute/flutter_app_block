import 'package:material_ui/material_ui.dart';

import '../app_picker_controller.dart';
import '../models/app_selection.dart';
import '../models/installed_app.dart';
import 'app_picker_scaffold.dart';
import 'app_picker_sheet.dart' show AppPickerLabels, AppPickerSheet;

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

/// How the picker is shown.
enum AppPickerStyle {
  /// A bottom sheet.
  sheet,

  /// A full screen.
  screen,
}

/// Opens the picker and waits for the result (null if cancelled).
Future<AppSelection?> showAppPicker(
  BuildContext context, {
  required AppPickerStyle style,
  required AppPickerLabels labels,
  AppPickerBuilder? builder,
  List<InstalledApp>? apps,
  Future<List<InstalledApp>>? appsFuture,
  AppSelection? initialSelection,
}) {
  // A load that fails early is shown by the picker, not reported as unhandled.
  appsFuture?.ignore();

  Widget host(AppPickerBuilder design) => AppPickerHost(
    builder: design,
    labels: labels,
    apps: apps,
    appsFuture: appsFuture,
    initialSelection: initialSelection,
  );

  if (style == AppPickerStyle.screen) {
    return Navigator.of(context).push<AppSelection>(
      MaterialPageRoute(
        builder: (_) => host(
          builder ?? (context, picker) => AppPickerScaffold(picker: picker),
        ),
      ),
    );
  }

  if (builder == null) {
    return AppPickerSheet.show(
      context,
      apps: apps,
      appsFuture: appsFuture,
      initialSelection: initialSelection,
      labels: labels,
    );
  }

  return showModalBottomSheet<AppSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: FractionallySizedBox(
        heightFactor: 0.9,
        // The keyboard is already handled above.
        child: MediaQuery.removeViewInsets(
          context: sheetContext,
          removeBottom: true,
          child: host(builder),
        ),
      ),
    ),
  );
}
