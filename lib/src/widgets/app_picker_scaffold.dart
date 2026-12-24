import 'package:material_ui/material_ui.dart';

import '../app_picker_controller.dart';
import '../models/installed_app.dart';
import 'app_picker_sheet.dart'
    show AppPickerBuilders, AppPickerContent, AppPickerTheme;

/// An app picker that works like a [Scaffold], with every part optional.
class AppPickerScaffold extends StatelessWidget {
  const AppPickerScaffold({
    super.key,
    required this.picker,
    this.appBar,
    this.body,
    this.itemBuilder,
    this.theme = const AppPickerTheme(),
    this.builders = const AppPickerBuilders(),
    this.backgroundColor,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  final AppPickerController picker;

  /// Replaces the default app bar.
  final PreferredSizeWidget? appBar;

  /// Replaces everything below the app bar.
  final Widget? body;

  /// Replaces one row of the default list.
  final Widget Function(BuildContext context, InstalledApp app)? itemBuilder;

  /// Restyles the default body.
  final AppPickerTheme theme;

  /// Replaces parts of the default body.
  final AppPickerBuilders builders;

  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar ?? AppBar(title: Text(picker.labels.title)),
      backgroundColor: backgroundColor,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body:
          body ??
          AppPickerContent(
            picker: picker,
            showTitle: false,
            itemBuilder: itemBuilder,
            theme: theme,
            builders: builders,
          ),
    );
  }
}
