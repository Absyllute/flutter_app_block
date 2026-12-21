/// A set of apps the user picked, to be blocked or unblocked.
///
/// You can't look inside it. On Android it holds package names, on iOS it holds
/// Apple's private tokens, and the plugin turns it into a string that only
/// the plugin understands. You get one from `openAppPicker()` and hand it
/// back to `block()`. You can also save it (see [toJson]).
///
/// A selection made on one platform only works on that platform.
class AppSelection {
  const AppSelection({
    required this.encoded,
    required this.appCount,
    required this.categoryCount,
  });

  /// A selection with nothing in it.
  static const AppSelection empty = AppSelection(
    encoded: '',
    appCount: 0,
    categoryCount: 0,
  );

  /// The plugin's private representation. Don't build or edit this yourself.
  final String encoded;

  /// How many apps are selected.
  final int appCount;

  /// How many app categories are selected (iOS only, always 0 on Android).
  final int categoryCount;

  /// True when nothing is selected.
  bool get isEmpty => appCount == 0 && categoryCount == 0;

  bool get isNotEmpty => !isEmpty;

  /// Turns the selection into a map you can save (for example as JSON).
  Map<String, Object> toJson() => {
    'encoded': encoded,
    'appCount': appCount,
    'categoryCount': categoryCount,
  };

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
