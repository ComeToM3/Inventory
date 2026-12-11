import 'title_orthography.dart';

/// Traitement linguistique des titres destiné à l’**interprétation**, pas à l’affichage.
///
/// Distinct de [TitleOrthography] (correction de présentation) et de
/// [InventoryName.normalizeForStorage] (titre stocké intact).
///
/// Produit une forme normalisée et des jetons de correspondance élargis
/// (morphologie, abréviations productives, fautes uniques, préfixes uniques)
/// sans modifier le texte saisi par l’utilisateur.
final class TitleInterpretation {
  const TitleInterpretation({
    required this.original,
    required this.normalized,
    required this.expandedNormalized,
    required this.surfaceTokens,
    required this.matchingTokens,
    required this.protectedTokens,
  });

  /// Titre tel que fourni (non muté).
  final String original;

  /// Surface normalisée (minuscules, accents repliés, ponctuation assouplie).
  final String normalized;

  /// Surface où chaque jeton non protégé est remplacé par sa forme
  /// d’interprétation unique (abréviation / préfixe / faute), si disponible.
  final String expandedNormalized;

  /// Jetons de surface après clitiques / morphologie légère.
  final List<String> surfaceTokens;

  /// Jetons élargis pour la correspondance (dédupliqués, ordre stable).
  final List<String> matchingTokens;

  /// Jetons protégés (casse significative, chiffres, tirets techniques).
  final Set<String> protectedTokens;
}

/// Capacités linguistiques locales partagées (FR / EN / ES légers).
abstract final class TitleLinguistics {
  static const minFuzzyLength = 4;
  static const minPrefixLength = 4;
  static const maxPrefixExpansionLength = 18;

  /// Abréviations productives courtes (trop ambiguës pour le préfixe unique).
  /// Généralisation de formes familières, pas une liste d’exemples oracles.
  static const Map<String, String> productiveAbbreviations = {
    'ordi': 'ordinateur',
    'ordis': 'ordinateur',
    'tel': 'telephone',
    'tels': 'telephone',
  };

  static Set<String>? _vocabulary;
  static Map<String, String>? _uniquePrefix;

  /// Alimente le lexique d’interprétation (termes mono-mot du domaine).
  static void seedVocabulary(Iterable<String> terms) {
    final vocab = <String>{};
    for (final term in terms) {
      final norm = normalize(term);
      if (norm.isEmpty || norm.contains(' ')) continue;
      if (norm.length < 3) continue;
      vocab.add(norm);
    }
    _vocabulary = vocab;
    _uniquePrefix = _buildUniquePrefixIndex(vocab);
  }

  static void clearVocabularyForTest() {
    _vocabulary = null;
    _uniquePrefix = null;
  }

  /// Minuscules, repli d’accents, ponctuation → espaces.
  ///
  /// Élisions FR (`l'`, `d'`, `qu'`) retirées **uniquement** lorsqu’une
  /// apostrophe est présente — un `L` d’unité (`45 L`) est conservé.
  static String normalize(String raw) {
    var s = raw.trim().toLowerCase();
    if (s.isEmpty) return '';
    // Élisions avant repli : l'ordinateur → ordinateur ; 45 l intact plus bas.
    s = s.replaceAll(RegExp(r"\b([dl]|qu)['’`]"), ' ');
    final buf = StringBuffer();
    for (final rune in s.runes) {
      final mapped = _foldRune[rune];
      if (mapped != null) {
        buf.write(mapped);
      } else {
        buf.writeCharCode(rune);
      }
    }
    s = buf.toString().replaceAll('œ', 'oe').replaceAll('æ', 'ae');
    s = s.replaceAll(RegExp(r"[’'`´]"), ' ');
    s = s.replaceAll(RegExp(r'[^a-z0-9\s\-]+'), ' ');
    s = s.replaceAll(RegExp(r'[\-]+'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }

  /// Interprète un titre pour la correspondance ultérieure.
  ///
  /// Par défaut **indépendant** de [TitleOrthography] (stems Hunspell), afin
  /// que la résolution sémantique soit stable quel que soit l’état de chargement
  /// du lexique d’affichage. Passer [includeDisplayOrthography] seulement pour
  /// des sondes explicites — pas pour le résolveur d’icônes.
  static TitleInterpretation interpret(
    String original, {
    bool includeDisplayOrthography = false,
  }) {
    final protected = _protectedSurfaces(original);
    final primary = normalize(original);

    final matching = <String>[];
    final seen = <String>{};

    void addMatch(String token) {
      if (token.isEmpty) return;
      if (seen.add(token)) matching.add(token);
    }

    void absorbNormalized(String norm, {required bool expandRepairs}) {
      if (norm.isEmpty) return;
      final parts = norm.split(' ');
      for (var i = 0; i < parts.length; i++) {
        final part = parts[i];
        if (part.isEmpty) continue;
        final singular = singularize(part);
        addMatch(part);
        addMatch(singular);

        final abbr = productiveAbbreviations[singular] ??
            productiveAbbreviations[part];
        if (abbr != null) addMatch(abbr);

        final isProtected = protected.contains(part) ||
            protected.contains(singular) ||
            _looksTechnical(part);
        if (isProtected || !expandRepairs) continue;

        final prefixHit = _uniquePrefixExpansion(singular);
        if (prefixHit != null) addMatch(prefixHit);

        final fuzzyHit = _uniqueFuzzyAgainstVocabulary(singular);
        if (fuzzyHit != null) addMatch(fuzzyHit);
      }
    }

    absorbNormalized(primary, expandRepairs: true);

    final primaryTokens = <String>[];
    final expandedParts = <String>[];
    if (primary.isNotEmpty) {
      for (final part in primary.split(' ')) {
        if (part.isEmpty) continue;
        final singular = singularize(part);
        primaryTokens.add(singular);
        final isProtected = protected.contains(part) ||
            protected.contains(singular) ||
            _looksTechnical(part);
        if (isProtected) {
          expandedParts.add(singular);
          continue;
        }
        final abbr = productiveAbbreviations[singular] ??
            productiveAbbreviations[part];
        final repaired = abbr ??
            _uniqueFuzzyAgainstVocabulary(singular) ??
            _uniquePrefixExpansion(singular) ??
            singular;
        expandedParts.add(repaired);
        addMatch(repaired);
      }
    }

    if (includeDisplayOrthography && TitleOrthography.instance.isReady) {
      final corrected = TitleOrthography.instance.correctTitle(original);
      if (corrected != original) {
        absorbNormalized(normalize(corrected), expandRepairs: false);
      }
    }

    return TitleInterpretation(
      original: original,
      normalized: primary,
      expandedNormalized: expandedParts.join(' '),
      surfaceTokens: primaryTokens,
      matchingTokens: matching,
      protectedTokens: protected,
    );
  }

  /// Singulier approximatif FR / EN / ES — conservateur.
  static String singularize(String token) {
    if (token.length <= 3) return token;
    if (token.endsWith('eaux') && token.length > 5) {
      return token.substring(0, token.length - 1); // eaux → eau
    }
    if (token.endsWith('aux') && token.length > 4) {
      return '${token.substring(0, token.length - 3)}al';
    }
    if (token.endsWith('ies') && token.length > 4) {
      return '${token.substring(0, token.length - 3)}y';
    }
    if (token.endsWith('ves') && token.length > 4) {
      return '${token.substring(0, token.length - 3)}f';
    }
    if (token.endsWith('ones') && token.length > 5) {
      return token.substring(0, token.length - 2); // ES limones → limon(es→)
    }
    // Invariants / formes déjà « s » / mots courts (sans, sous, kits…).
    if (RegExp(r'(is|us|as|os|ss)$').hasMatch(token)) return token;
    if (token.endsWith('s') && token.length > 4) {
      return token.substring(0, token.length - 1);
    }
    if (token.endsWith('x') && token.length > 4) {
      return token.substring(0, token.length - 1);
    }
    return token;
  }

  static Set<String> _protectedSurfaces(String original) {
    final out = <String>{};
    final matches = RegExp(r'\S+').allMatches(original).toList();
    for (var i = 0; i < matches.length; i++) {
      final raw = matches[i].group(0)!;
      if (_isProtectedRaw(raw, isFirstToken: i == 0)) {
        final norm = normalize(raw);
        if (norm.isNotEmpty) {
          for (final part in norm.split(' ')) {
            if (part.isNotEmpty) out.add(part);
          }
        }
      }
    }
    return out;
  }

  /// Protège acronymes, camelCase, chiffres, tirets techniques et noms propres
  /// en Title Case **non initiaux** (`Yamaha`). Un simple `Lampe` initial reste
  /// un jeton de contenu (casse de phrase).
  static bool _isProtectedRaw(String token, {required bool isFirstToken}) {
    if (RegExp(r'\d').hasMatch(token)) return true;
    if (token.contains('-') && RegExp(r'[A-Za-z]').hasMatch(token)) {
      return true;
    }
    if (token == token.toLowerCase()) return false;
    if (token == token.toUpperCase() && token.length >= 2) return true;
    final letters = token.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (letters.length >= 2) {
      final rest = letters.substring(1);
      if (RegExp(r'[A-Z]').hasMatch(rest)) return true; // DeWalt, iPhone
    }
    if (!isFirstToken &&
        token.isNotEmpty &&
        token[0].toUpperCase() == token[0] &&
        token[0].toLowerCase() != token[0]) {
      return true; // marque / nom propre après la tête
    }
    return false;
  }

  static bool _looksTechnical(String token) {
    if (token.length <= 3 && RegExp(r'^[a-z]+[0-9]+|[0-9]+[a-z]+$').hasMatch(token)) {
      return true;
    }
    return RegExp(r'\d').hasMatch(token);
  }

  static String? _uniquePrefixExpansion(String token) {
    if (token.length < minPrefixLength) return null;
    if (token.length > maxPrefixExpansionLength) return null;
    final index = _uniquePrefix;
    if (index == null) return null;
    return index[token];
  }

  static String? _uniqueFuzzyAgainstVocabulary(String token) {
    if (token.length < minFuzzyLength) return null;
    final vocab = _vocabulary;
    if (vocab == null || vocab.isEmpty) return null;
    if (vocab.contains(token)) return null;

    String? hit;
    for (final candidate in _edits(token)) {
      if (!vocab.contains(candidate)) continue;
      if (hit == null) {
        hit = candidate;
      } else if (hit != candidate) {
        return null; // ambigu
      }
    }
    return hit;
  }

  static Map<String, String> _buildUniquePrefixIndex(Set<String> vocab) {
    final buckets = <String, Set<String>>{};
    for (final word in vocab) {
      if (word.length < minPrefixLength + 1) continue;
      final max = word.length < maxPrefixExpansionLength
          ? word.length
          : maxPrefixExpansionLength;
      for (var len = minPrefixLength; len < max; len++) {
        final prefix = word.substring(0, len);
        if (vocab.contains(prefix)) continue; // préfixe déjà terme autonome
        buckets.putIfAbsent(prefix, () => <String>{}).add(word);
      }
    }
    final unique = <String, String>{};
    for (final entry in buckets.entries) {
      if (entry.value.length == 1) {
        unique[entry.key] = entry.value.first;
      }
    }
    return unique;
  }

  static Set<String> _edits(String word) {
    const letters = 'abcdefghijklmnopqrstuvwxyz';
    final out = <String>{};
    for (var i = 0; i < word.length; i++) {
      out.add(word.substring(0, i) + word.substring(i + 1));
      for (var j = 0; j < letters.length; j++) {
        final ch = letters[j];
        out.add(word.substring(0, i) + ch + word.substring(i + 1));
        out.add(word.substring(0, i) + ch + word.substring(i));
      }
    }
    for (var j = 0; j < letters.length; j++) {
      out.add(word + letters[j]);
    }
    for (var i = 0; i < word.length - 1; i++) {
      out.add(
        word.substring(0, i) +
            word[i + 1] +
            word[i] +
            word.substring(i + 2),
      );
    }
    out.remove(word);
    out.remove('');
    return out;
  }
}

const Map<int, String> _foldRune = {
  0x00E0: 'a',
  0x00E1: 'a',
  0x00E2: 'a',
  0x00E3: 'a',
  0x00E4: 'a',
  0x00E5: 'a',
  0x00E8: 'e',
  0x00E9: 'e',
  0x00EA: 'e',
  0x00EB: 'e',
  0x00EC: 'i',
  0x00ED: 'i',
  0x00EE: 'i',
  0x00EF: 'i',
  0x00F2: 'o',
  0x00F3: 'o',
  0x00F4: 'o',
  0x00F5: 'o',
  0x00F6: 'o',
  0x00F9: 'u',
  0x00FA: 'u',
  0x00FB: 'u',
  0x00FC: 'u',
  0x00FD: 'y',
  0x00FF: 'y',
  0x00F1: 'n',
  0x00E7: 'c',
  0x0101: 'a',
  0x0113: 'e',
  0x012B: 'i',
  0x014D: 'o',
  0x016B: 'u',
  0x00F8: 'o',
  0x0142: 'l',
  0x015B: 's',
  0x0161: 's',
  0x017E: 'z',
  0x017A: 'z',
  0x017C: 'z',
  0x0107: 'c',
  0x010D: 'c',
  0x0144: 'n',
  0x0117: 'e',
  0x0119: 'e',
  0x012F: 'i',
  0x016F: 'u',
};
