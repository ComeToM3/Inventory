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

  /// Corrects reliable misspellings when the lexicon is ready, then applies
  /// selective title case (FR / EN / ES): each significant word gets an initial
  /// capital, while linking words (articles, determiners, prepositions,
  /// conjunctions) stay lowercase except at the start of the title. Elided
  /// prefixes (`d'`, `l'`, `qu'`, …) stay lowercase mid-title while capitalizing
  /// their stem (`Huile d'Olive`). Any word that already contains an uppercase
  /// letter is left unchanged (`iPhone`, `USB`, `M4`, `MSR`).
  static String display(String name) {
    if (name.isEmpty) return name;
    final corrected = TitleOrthography.instance.correctTitle(name);
    final buffer = StringBuffer();
    var isFirstWord = true;
    for (final match in RegExp(r'\s+|\S+').allMatches(corrected)) {
      final part = match.group(0)!;
      if (part.trim().isEmpty) {
        buffer.write(part);
      } else {
        buffer.write(_presentWord(part, isFirstWord: isFirstWord));
        isFirstWord = false;
      }
    }
    return buffer.toString();
  }

  static final RegExp _elisionPattern = RegExp(
    r"^([dlcjmnst]|qu)(['’])(.+)$",
  );

  static const Set<String> _minorWords = {
    // Français
    'le', 'la', 'les', 'un', 'une', 'des', 'du', 'au', 'aux',
    'à', 'de', 'en', 'par', 'pour', 'sans', 'sous', 'sur', 'vers', 'avec',
    'dans', 'chez', 'entre', 'contre',
    'et', 'ou', 'ni', 'mais', 'que', 'qui', 'dont', 'comme',
    'ce', 'cet', 'cette', 'ces',
    // Anglais
    'a', 'an', 'the',
    'and', 'but', 'nor', 'or', 'so', 'yet',
    'at', 'by', 'for', 'from', 'in', 'into', 'of', 'on', 'to', 'with',
    'without', 'as', 'per', 'via',
    // Espagnol
    'el', 'los', 'las', 'una', 'unos', 'unas', 'al', 'del',
    'con', 'desde', 'hacia', 'hasta', 'para', 'por', 'según', 'sin', 'sobre',
    'y', 'e', 'o', 'u', 'pero', 'sino', 'como',
  };

  static String _presentWord(String word, {required bool isFirstWord}) {
    if (word.trim().isEmpty) return word;
    if (word != word.toLowerCase()) return word;
    final elision = _elisionPattern.firstMatch(word);
    if (elision != null) {
      final prefix = elision.group(1)!;
      final apostrophe = elision.group(2)!;
      final stem = elision.group(3)!;
      final presentedPrefix = isFirstWord ? _capitalizeFirst(prefix) : prefix;
      final presentedStem = _presentWord(stem, isFirstWord: true);
      return '$presentedPrefix$apostrophe$presentedStem';
    }
    if (!isFirstWord && _minorWords.contains(word)) {
      return word;
    }
    return _capitalizeFirst(word);
  }

  static String _capitalizeFirst(String word) {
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
