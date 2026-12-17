/// Structured précisions for an [InventoryAction], persisted in the existing
/// free-text `notes` column (V4-15-C1).
///
/// Points are stored as newline-separated lines (no leading bullet glyph).
/// Legacy free text (single block or multi-line) is read as an ordered list
/// without data loss. Empty / blank-only content serializes to null.
abstract final class ActionNotes {
  /// Soft ceiling shared with [InventoryEngine] note normalization.
  static const maxStoredLength = 2000;

  /// Parses persisted [raw] into ordered non-empty points.
  ///
  /// Splits on newlines; strips a leading bullet (`•`, `-`, `*`, `·`) when
  /// present so already-decorated text remains editable as plain points.
  static List<String> parse(String? raw) {
    if (raw == null) return const [];
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const [];
    final points = <String>[];
    for (final line in trimmed.split('\n')) {
      final point = _stripLeadingBullet(line.trim());
      if (point.isNotEmpty) points.add(point);
    }
    return points;
  }

  /// Joins [points] for storage. Blank points are dropped. Returns null when
  /// nothing remains. Truncates to [maxStoredLength] without splitting mid-list
  /// greedily: keeps whole points while under the ceiling.
  static String? serialize(Iterable<String> points) {
    final cleaned = <String>[];
    for (final raw in points) {
      final point = raw.trim();
      if (point.isNotEmpty) cleaned.add(point);
    }
    if (cleaned.isEmpty) return null;

    final buffer = StringBuffer();
    for (var i = 0; i < cleaned.length; i++) {
      final candidate = i == 0 ? cleaned[i] : '${buffer.toString()}\n${cleaned[i]}';
      if (candidate.length > maxStoredLength) {
        if (buffer.isEmpty) {
          return cleaned[i].substring(0, maxStoredLength);
        }
        break;
      }
      if (i > 0) buffer.writeln();
      buffer.write(cleaned[i]);
    }
    final result = buffer.toString();
    return result.isEmpty ? null : result;
  }

  static String _stripLeadingBullet(String line) {
    if (line.isEmpty) return line;
    final first = line[0];
    if (first == '•' || first == '-' || first == '*' || first == '·') {
      return line.substring(1).trimLeft();
    }
    return line;
  }
}
