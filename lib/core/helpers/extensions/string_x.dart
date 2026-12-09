/// Pure, throw-free [String] helpers for form and model code.
extension StringX on String? {
  /// True when the value is null, empty or whitespace only.
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;

  /// The trimmed value, or '' when null — safe for Firestore fields.
  String get orEmpty => this?.trim() ?? '';
}

extension StringValueX on String {
  /// First letter upper-cased, rest untouched; '' stays ''.
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
