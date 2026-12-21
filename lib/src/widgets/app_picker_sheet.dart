import 'package:material_ui/material_ui.dart';

import '../models/app_selection.dart';
import '../models/installed_app.dart';

/// The texts used by [AppPickerSheet]. Change them to translate the picker.
class AppPickerLabels {
  const AppPickerLabels({
    this.title = 'Choose apps',
    this.searchHint = 'Search apps',
    this.done = 'Done',
    this.cancel = 'Cancel',
    this.noResults = 'No apps found',
  });

  final String title;
  final String searchHint;
  final String done;
  final String cancel;
  final String noResults;
}

/// A ready-made app picker: a search box and a list of apps with checkboxes.
///
/// Open it with [AppPickerSheet.show]. It returns:
/// * an [AppSelection] when the user taps Done (empty if nothing was ticked),
/// * `null` when the user cancels or swipes the sheet away.
///
/// Prefer your own design? Skip this widget, build your list from
/// `AppBlocker.instance.getInstalledApps()` and create the result with
/// `AppSelection.fromPackageNames`.
class AppPickerSheet extends StatefulWidget {
  const AppPickerSheet({
    super.key,
    required this.apps,
    this.initialSelection,
    this.labels = const AppPickerLabels(),
  });

  /// The apps to show, usually from `getInstalledApps()`.
  final List<InstalledApp> apps;

  /// Apps that start out ticked.
  final AppSelection? initialSelection;

  final AppPickerLabels labels;

  /// Shows the picker in a bottom sheet and waits for the result.
  static Future<AppSelection?> show(
    BuildContext context, {
    required List<InstalledApp> apps,
    AppSelection? initialSelection,
    AppPickerLabels labels = const AppPickerLabels(),
  }) {
    return showModalBottomSheet<AppSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        // Lifts the sheet above the keyboard while the user is searching.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: 0.9,
          child: AppPickerSheet(
            apps: apps,
            initialSelection: initialSelection,
            labels: labels,
          ),
        ),
      ),
    );
  }

  @override
  State<AppPickerSheet> createState() => _AppPickerSheetState();
}

class _AppPickerSheetState extends State<AppPickerSheet> {
  // Package names that are ticked. Kept separate from the search, so ticks
  // stay when the list is filtered.
  late final Set<String> _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = {...?widget.initialSelection?.packageNames};
  }

  List<InstalledApp> get _visibleApps {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.apps;
    return widget.apps
        .where((app) => app.name.toLowerCase().contains(query))
        .toList();
  }

  void _toggle(String packageName, bool? checked) {
    setState(() {
      if (checked ?? false) {
        _selected.add(packageName);
      } else {
        _selected.remove(packageName);
      }
    });
  }

  void _finish() {
    Navigator.of(context).pop(AppSelection.fromPackageNames(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    final visible = _visibleApps;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(labels.cancel),
              ),
              Expanded(
                child: Text(
                  labels.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(onPressed: _finish, child: Text(labels.done)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: labels.searchHint,
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(child: Text(labels.noResults))
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final app = visible[index];
                    final icon = app.icon;
                    return CheckboxListTile(
                      value: _selected.contains(app.packageName),
                      onChanged: (checked) => _toggle(app.packageName, checked),
                      secondary: icon == null
                          ? const Icon(Icons.apps)
                          : Image.memory(icon, width: 40, height: 40),
                      title: Text(app.name),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
