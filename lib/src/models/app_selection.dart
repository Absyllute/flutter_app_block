import 'dart:convert';

/// A set of apps the user picked, to be blocked or unblocked.
///
/// You can't look inside it on iOS: Apple hands out private tokens instead of
/// app names. On Android it holds package names, which you can read with
/// [packageNames]. You get one from `openAppPicker()` (or build one yourself
/// with [AppSelection.fromPackageNames] for a custom picker) and hand it back
/// to `block()`. You can also save it (see [toJson]).
///
/// A selection made on one platform only works on that platform.
class AppSelection {
  const AppSelection({
    required this.encoded,
    required this.appCount,
    required this.categoryCount,
  });

  /// Android only: builds a selection from package names, for example the
  /// ones your own picker collected. Duplicates and blank names are ignored,
  /// and the order doesn't matter. No names gives [AppSelection.empty].
  factory AppSelection.fromPackageNames(Iterable<String> packageNames) {
    final unique =
        packageNames.where((name) => name.trim().isNotEmpty).toSet().toList()
          ..sort();
    if (unique.isEmpty) return empty;

    return AppSelection(
      encoded: '$_androidPrefix${jsonEncode(unique)}',
      appCount: unique.length,
      categoryCount: 0,
    );
  }

  /// Rebuilds a selection from a saved map. Throws [FormatException] if the
  /// map is missing fields or has the wrong types.
  factory AppSelection.fromJson(Map<String, Object?> json) {
    final encoded = json['encoded'];
    final appCount = json['appCount'];
    final categoryCount = json['categoryCount'];

    if (encoded is! String || appCount is! int || categoryCount is! int) {
      throw const FormatException('Invalid AppSelection data.');
    }

    return AppSelection(
      encoded: encoded,
      appCount: appCount,
      categoryCount: categoryCount,
    );
  }

  /// A selection with nothing in it.
  static const AppSelection empty = AppSelection(
    encoded: '',
    appCount: 0,
    categoryCount: 0,
  );

  static const String _androidPrefix = 'android:';

  /// The plugin's private representation. Don't build or edit this yourself.
  final String encoded;

  /// How many apps are selected.
  final int appCount;

  /// How many app categories are selected (iOS only, always 0 on Android).
  final int categoryCount;

  /// True when nothing is selected.
  bool get isEmpty => appCount == 0 && categoryCount == 0;

  bool get isNotEmpty => !isEmpty;

  /// Android only: the package names in this selection, sorted.
  ///
  /// Empty for iOS selections (Apple doesn't reveal which apps were picked)
  /// and for [AppSelection.empty].
  List<String> get packageNames {
    if (!encoded.startsWith(_androidPrefix)) return const [];

    try {
      final decoded = jsonDecode(encoded.substring(_androidPrefix.length));
      if (decoded is List) {
        return List.unmodifiable(decoded.whereType<String>());
      }
    } on FormatException {
      // Not valid JSON. Treat it as having no names.
    }
    return const [];
  }

  /// Turns the selection into a map you can save (for example as JSON).
  Map<String, Object> toJson() => {
    'encoded': encoded,
    'appCount': appCount,
    'categoryCount': categoryCount,
  };

  @override
  bool operator ==(Object other) =>
      other is AppSelection &&
      other.encoded == encoded &&
      other.appCount == appCount &&
      other.categoryCount == categoryCount;

  @override
  int get hashCode => Object.hash(encoded, appCount, categoryCount);

  @override
  String toString() =>
      'AppSelection(apps: $appCount, categories: $categoryCount)';
}
