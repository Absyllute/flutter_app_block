import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/app_selection.dart';
import '../models/installed_app.dart';

String _defaultSelectedCount(int count) => '$count selected';

/// The texts used by [AppPickerSheet]. Change them to translate the picker.
class AppPickerLabels {
  const AppPickerLabels({
    this.title = 'Choose apps',
    this.selectedCount = _defaultSelectedCount,
    this.searchHint = 'Search apps',
    this.done = 'Done',
    this.cancel = 'Cancel',
    this.noResults = 'No apps found',
    this.loadFailed = 'Could not load apps',
  });

  final String title;

  /// Builds the line under the title, like "3 selected".
  final String Function(int count) selectedCount;

  final String searchHint;
  final String done;
  final String cancel;
  final String noResults;
  final String loadFailed;
}

/// A ready-made app picker: a search box and a list of apps with checkboxes.
///
/// It follows the theme of your app, so it works in light and dark mode
/// without any setup.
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
    this.apps,
    this.appsFuture,
    this.initialSelection,
    this.labels = const AppPickerLabels(),
  }) : assert(apps != null || appsFuture != null, 'Give apps or appsFuture.');

  /// Apps you already have. They show immediately.
  final List<InstalledApp>? apps;

  /// Apps that are still loading. They replace [apps] when they arrive.
  final Future<List<InstalledApp>>? appsFuture;

  /// Apps that start out ticked.
  final AppSelection? initialSelection;

  final AppPickerLabels labels;

  /// Shows the picker in a bottom sheet and waits for the result.
  /// Pass [apps], [appsFuture], or both.
  static Future<AppSelection?> show(
    BuildContext context, {
    List<InstalledApp>? apps,
    Future<List<InstalledApp>>? appsFuture,
    AppSelection? initialSelection,
    AppPickerLabels labels = const AppPickerLabels(),
  }) {
    // If loading fails before the sheet is built, don't report it as an
    // unhandled error. The sheet still receives it and shows a message.
    appsFuture?.ignore();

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
            appsFuture: appsFuture,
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
  final _searchController = TextEditingController();
  String _query = '';

  // The apps on screen. null while we have nothing to show yet.
  List<InstalledApp>? _apps;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _selected = {...?widget.initialSelection?.packageNames};
    _apps = widget.apps;
    final future = widget.appsFuture;
    if (future != null) _waitFor(future);
  }

  Future<void> _waitFor(Future<List<InstalledApp>> future) async {
    try {
      final apps = await future;
      // The sheet may have been closed while we were waiting.
      if (mounted) setState(() => _apps = apps);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<InstalledApp> get _visibleApps {
    final apps = _apps ?? const <InstalledApp>[];
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return apps;
    return apps.where((app) => app.name.toLowerCase().contains(query)).toList();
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

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _finish() {
    Navigator.of(context).pop(AppSelection.fromPackageNames(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = widget.labels;
    final visible = _visibleApps;

    return Column(
      children: [
        // Title and how many apps are ticked.
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(labels.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  labels.selectedCount(_selected.length),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Search box.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: labels.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _clearSearch,
                    ),
              filled: true,
              fillColor: scheme.surfaceContainerHigh,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: scheme.primary, width: 2),
              ),
            ),
          ),
        ),

        // The apps.
        Expanded(
          child: _apps == null
              // Nothing to show yet: a spinner, or an error message.
              ? (_failed
                    ? _EmptyState(
                        icon: Icons.error_outline,
                        text: labels.loadFailed,
                      )
                    : const Center(child: CircularProgressIndicator()))
              : visible.isEmpty
              ? _EmptyState(text: labels.noResults)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final app = visible[index];
                    final ticked = _selected.contains(app.packageName);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: CheckboxListTile(
                        value: ticked,
                        onChanged: (checked) =>
                            _toggle(app.packageName, checked),
                        controlAffinity: ListTileControlAffinity.trailing,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        tileColor: ticked
                            ? scheme.secondaryContainer.withValues(alpha: 0.6)
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        secondary: _AppIcon(icon: app.icon),
                        title: Text(
                          app.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Buttons.
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(labels.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _finish,
                    child: Text(labels.done),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// An app icon with rounded corners, or a plain placeholder.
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text, this.icon = Icons.search_off});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 48, color: color),
          const SizedBox(height: 12),
          Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: color)),
        ],
      ),
    );
  }
}
