/// Serialization helpers for dates exchanged between Dart and Swift.
///
/// - Exact timestamps (date + time) are transmitted as Unix epoch milliseconds
///   in UTC to avoid timezone parsing ambiguities.
/// - Calendar-only dates (used by `DeusNativeMultiDatePicker`) are transmitted as
///   `yyyy-MM-dd` strings in the local calendar so day shifts never occur across
///   timezone conversions.
abstract final class DeusNativeDateCodec {
  /// Encodes a [DateTime] as Unix epoch milliseconds (UTC).
  static int? encodeTimestamp(DateTime? date) => date?.toUtc().millisecondsSinceEpoch;

  /// Decodes Unix epoch milliseconds (UTC) into a local [DateTime].
  static DateTime? decodeTimestamp(Object? value) {
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true).toLocal();
    }
    return null;
  }

  /// Encodes a [DateTime] as a calendar day string (`yyyy-MM-dd`).
  static String encodeDay(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Decodes a calendar day string (`yyyy-MM-dd`) into a local midnight [DateTime].
  static DateTime? decodeDay(Object? value) {
    if (value is! String) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Encodes a set/list of calendar dates as sorted `yyyy-MM-dd` strings.
  static List<String> encodeDays(Iterable<DateTime> dates) {
    final encoded = dates.map(encodeDay).toSet().toList()..sort();
    return encoded;
  }

  /// Decodes a list of `yyyy-MM-dd` strings into a list of local [DateTime]s.
  static List<DateTime> decodeDays(Object? value) {
    if (value is! List) return const [];
    final result = <DateTime>[];
    for (final item in value) {
      final parsed = decodeDay(item);
      if (parsed != null) result.add(parsed);
    }
    return result;
  }
}
