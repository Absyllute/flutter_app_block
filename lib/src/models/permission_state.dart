import 'package:flutter/foundation.dart' show listEquals;

/// The overall answer to "can we block apps right now?"
enum PermissionStatus {
  /// Everything needed is allowed.
  granted,

  /// The user said no.
  denied,

  /// The system forbids it (for example parental restrictions on iOS).
  restricted,

  /// The user hasn't been asked yet.
  notDetermined,
}

/// One specific thing that must be allowed before blocking works.
enum PermissionRequirement {
  /// iOS: Screen Time (Family Controls) access.
  familyControls,

  /// Android: the Accessibility service.
  accessibility,

  /// Android 13+: showing notifications.
  notifications,
}

/// The result of checking or requesting permissions.
class PermissionState {
  PermissionState({
    required this.status,
    List<PermissionRequirement> missing = const [],
  }) : missing = List.unmodifiable(missing);

  /// Everything is allowed and nothing is missing.
  factory PermissionState.granted() =>
      PermissionState(status: PermissionStatus.granted);

  final PermissionStatus status;

  /// What is still missing. Use it to tell the user what to turn on.
  final List<PermissionRequirement> missing;

  bool get isGranted => status == PermissionStatus.granted;

  @override
  bool operator ==(Object other) =>
      other is PermissionState &&
      other.status == status &&
      listEquals(other.missing, missing);

  @override
  int get hashCode => Object.hash(status, Object.hashAll(missing));

  @override
  String toString() => 'PermissionState($status, missing: $missing)';
}
