import 'inventory_exception.dart';
import 'title_linguistics.dart';
import 'title_orthography.dart';

/// Name rules shared by storage writes and UI presentation.
///
/// [normalizeForStorage] keeps the typed text. [display] is presentation only.
/// [uniquenessKey] is comparison-only (V4-ACT-03 / R5).
abstract final class InventoryName {
  static const maxLength = 80;

  /// Comparison key for goods / item-container uniqueness in Biens.
  ///
  /// Reuses [TitleLinguistics.normalize] (case, accents, spacing). Does **not**
  /// apply semantic expansion, synonyms, or approximate orthography.
  static String uniquenessKey(String name) => TitleLinguistics.normalize(name);

  /// Corrects reliable misspellings when the lexicon is ready, then capitalizes
  /// each fully lowercase word. A word that already contains an uppercase
  /// letter is left unchanged (`iPhone`, `USB`, `M4`, `MSR`).
  static String display(String name) {
    if (name.isEmpty) return name;
    final corrected = TitleOrthography.instance.correctTitle(name);
    final buffer = StringBuffer();
    for (final match in RegExp(r'\s+|\S+').allMatches(corrected)) {
      final part = match.group(0)!;
      buffer.write(_presentWord(part));
    }
    return buffer.toString();
  }

  static String _presentWord(String word) {
    if (word.trim().isEmpty) return word;
    if (word != word.toLowerCase()) return word;
    final runes = word.runes.toList(growable: false);
    if (runes.isEmpty) return word;
    final first = String.fromCharCode(runes.first);
    final upper = first.toUpperCase();
    if (upper == first) return word;
    return upper + String.fromCharCodes(runes.skip(1));
  }

  /// Trim, reject an empty title, and enforce [maxLength].
  ///
  /// Does not change letters, accents, case, or internal punctuation.
  /// A stored name longer than [maxLength] may be re-saved unchanged.
  static String normalizeForStorage(
    String name, {
    String? existingStored,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const InventoryException(InventoryErrorCode.emptyName);
    }
    final existing = existingStored?.trim();
    final unchanged = existing != null && trimmed == existing;
    if (trimmed.length > maxLength && !unchanged) {
      throw const InventoryException(InventoryErrorCode.nameTooLong);
    }
    return trimmed;
  }
}
