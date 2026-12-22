import 'package:flutter/foundation.dart';

import 'models/app_selection.dart';
import 'models/installed_app.dart';
import 'widgets/app_picker_sheet.dart' show AppPickerLabels;

/// Holds what an app picker shows and does. Use it to build your own design.
class AppPickerController extends ChangeNotifier {
  AppPickerController({
    required this.onDone,
    required this.onCancel,
    List<InstalledApp>? apps,
    Future<List<InstalledApp>>? appsFuture,
    AppSelection? initialSelection,
    this.labels = const AppPickerLabels(),
  }) : _apps = apps,
       _selected = {...?initialSelection?.packageNames} {
    if (appsFuture != null) _waitFor(appsFuture);
  }

  /// Called by [done] with the chosen apps.
  final void Function(AppSelection selection) onDone;

  /// Called by [cancel].
  final VoidCallback onCancel;

  final AppPickerLabels labels;

  // Kept separate from the search, so ticks stay when the list is filtered.
  final Set<String> _selected;
  List<InstalledApp>? _apps;
  String _query = '';
  bool _failed = false;
  bool _disposed = false;

  /// The apps to show, filtered by the search.
  List<InstalledApp> get apps {
    final all = _apps ?? const <InstalledApp>[];
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return all;
    return all.where((app) => app.name.toLowerCase().contains(query)).toList();
  }

  bool get isLoading => _apps == null && !_failed;
  bool get hasError => _apps == null && _failed;
  String get query => _query;
  int get selectedCount => _selected.length;

  bool isSelected(InstalledApp app) => _selected.contains(app.packageName);

  /// Ticks or unticks an app.
  void toggle(InstalledApp app) {
    if (!_selected.remove(app.packageName)) _selected.add(app.packageName);
    notifyListeners();
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  void done() => onDone(AppSelection.fromPackageNames(_selected));

  void cancel() => onCancel();

  Future<void> _waitFor(Future<List<InstalledApp>> future) async {
    try {
      _apps = await future;
    } catch (_) {
      _failed = true;
    }
    // The picker may have been closed while we were waiting.
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
