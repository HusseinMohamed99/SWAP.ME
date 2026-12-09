/// Pure version-gate logic for Firebase Remote Config.
///
/// No Firebase, no Flutter: every function here is unit-testable and
/// defensive, because the values come from a console the app does not
/// control. Malformed input never forces an update on its own.
library;

/// Remote Config parameter names, exactly as published in the
/// Firebase console for the Baddilha project.
abstract final class RemoteConfigKeys {
  static const String latestVersion = 'latest_version';
  static const String minSupportedVersion = 'min_supported_version';
  static const String forceUpdate = 'force_update';
  static const String maintenanceMessageAr = 'maintenance_message_ar';
  static const String maintenanceMessageEn = 'maintenance_message_en';
}

/// The values the startup gate consumes, already read from Remote
/// Config (or from [defaults] when the fetch failed / never ran).
class RemoteConfigValues {
  const RemoteConfigValues({
    required this.latestVersion,
    required this.minSupportedVersion,
    required this.forceUpdate,
    required this.maintenanceMessageAr,
    required this.maintenanceMessageEn,
  });

  /// Safe in-app defaults (phase F, 2.1.0): the current release is
  /// the latest, the previous release (2.0.0) is still supported,
  /// nothing is forced, no maintenance banner. With these values
  /// the gate lets both 2.1.0 and 2.0.0 in, so a failed fetch can
  /// never lock anyone out or force an update on its own. The
  /// console should publish the same latest/minimum/force values.
  static const RemoteConfigValues defaults = RemoteConfigValues(
    latestVersion: '2.1.0',
    minSupportedVersion: '2.0.0',
    forceUpdate: false,
    maintenanceMessageAr: '',
    maintenanceMessageEn: '',
  );

  /// The same defaults as the map handed to `setDefaults`.
  static const Map<String, Object> defaultsMap = <String, Object>{
    RemoteConfigKeys.latestVersion: '2.1.0',
    RemoteConfigKeys.minSupportedVersion: '2.0.0',
    RemoteConfigKeys.forceUpdate: false,
    RemoteConfigKeys.maintenanceMessageAr: '',
    RemoteConfigKeys.maintenanceMessageEn: '',
  };

  final String latestVersion;
  final String minSupportedVersion;
  final bool forceUpdate;
  final String maintenanceMessageAr;
  final String maintenanceMessageEn;

  /// Maintenance text for [languageCode], falling back to the other
  /// language when only one was published. Empty when none.
  String maintenanceMessageFor(String languageCode) {
    final ar = maintenanceMessageAr.trim();
    final en = maintenanceMessageEn.trim();
    if (languageCode == 'ar') return ar.isNotEmpty ? ar : en;
    return en.isNotEmpty ? en : ar;
  }
}

/// Parses a dotted numeric version (`2.0.0`, `2.0`, `v2.0.0+2`) into
/// its numeric parts. Returns null for anything malformed (empty,
/// non-numeric segments, negative numbers) so callers can treat bad
/// console values as "unknown" instead of crashing or forcing.
List<int>? parseVersion(String raw) {
  var value = raw.trim();
  if (value.isEmpty) return null;
  if (value.startsWith('v') || value.startsWith('V')) {
    value = value.substring(1);
  }
  // Drop build metadata / pre-release suffixes: 2.0.0+2, 2.0.0-beta.
  final plus = value.indexOf('+');
  if (plus >= 0) value = value.substring(0, plus);
  final dash = value.indexOf('-');
  if (dash >= 0) value = value.substring(0, dash);
  if (value.isEmpty) return null;
  final parts = <int>[];
  for (final segment in value.split('.')) {
    if (segment.isEmpty) return null;
    final number = int.tryParse(segment);
    if (number == null || number < 0) return null;
    parts.add(number);
  }
  return parts;
}

/// Compares two dotted versions: negative when [a] < [b], zero when
/// equal (missing segments count as 0, so `2.0` == `2.0.0`), positive
/// when [a] > [b]. Returns null when either side is malformed.
int? compareVersions(String a, String b) {
  final left = parseVersion(a);
  final right = parseVersion(b);
  if (left == null || right == null) return null;
  final length = left.length > right.length ? left.length : right.length;
  for (var i = 0; i < length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) return l.compareTo(r);
  }
  return 0;
}

/// What the startup gate decided for this launch.
class GateDecision {
  const GateDecision({
    required this.requiresUpdate,
    required this.latestVersion,
    required this.maintenanceMessageAr,
    required this.maintenanceMessageEn,
  });

  /// True when the user must update before using the app: either the
  /// console set `force_update`, or this build is below
  /// `min_supported_version`.
  final bool requiresUpdate;

  /// Latest published version, for display on the update screen.
  final String latestVersion;

  final String maintenanceMessageAr;
  final String maintenanceMessageEn;

  bool get hasMaintenanceMessage =>
      maintenanceMessageAr.trim().isNotEmpty ||
      maintenanceMessageEn.trim().isNotEmpty;

  String maintenanceMessageFor(String languageCode) {
    final ar = maintenanceMessageAr.trim();
    final en = maintenanceMessageEn.trim();
    if (languageCode == 'ar') return ar.isNotEmpty ? ar : en;
    return en.isNotEmpty ? en : ar;
  }
}

/// Decides the gate for [currentVersion] against [values].
///
/// A malformed `min_supported_version` never forces an update by
/// itself; only an explicit `force_update=true` or a parseable
/// minimum above the current version does.
GateDecision evaluateGate({
  required String currentVersion,
  required RemoteConfigValues values,
}) {
  final belowMinimum = compareVersions(
    currentVersion,
    values.minSupportedVersion,
  );
  final requiresUpdate =
      values.forceUpdate || (belowMinimum != null && belowMinimum < 0);
  return GateDecision(
    requiresUpdate: requiresUpdate,
    latestVersion: values.latestVersion.trim().isEmpty
        ? currentVersion
        : values.latestVersion.trim(),
    maintenanceMessageAr: values.maintenanceMessageAr,
    maintenanceMessageEn: values.maintenanceMessageEn,
  );
}
