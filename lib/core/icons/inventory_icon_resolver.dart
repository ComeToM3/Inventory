import 'package:flutter/material.dart';

import '../domain/inventory_models.dart';
import '../domain/title_linguistics.dart';
import 'inventory_icon_catalog.dart';
import 'inventory_icon_dictionary.dart';
import 'inventory_icon_entry.dart';
import 'inventory_icon_spec.dart';

/// Offline name → icon resolution with deterministic semantic priorities.
///
/// S’appuie sur [TitleLinguistics] (jetons élargis, **sans** Hunspell) puis
/// privilégie le concept principal désigné : expressions lexicalisées,
/// tête nominale, relégation des qualificatifs / marques / mesures, abstention
/// si coordination ambiguë.
abstract final class InventoryIconResolver {
  static Map<String, List<InventoryIconEntry>>? _byNormalized;
  static List<(String, InventoryIconEntry)>? _phrases;
  static bool _linguisticsSeeded = false;

  /// Mots-outils / connecteurs — ne désignent pas l’objet.
  static const Set<String> _stopwords = {
    'a', 'au', 'aux', 'avec', 'chez', 'd', 'de', 'del', 'des', 'du', 'el',
    'en', 'et', 'for', 'from', 'in', 'la', 'las', 'le', 'les', 'los', 'o',
    'of', 'on', 'or', 'ou', 'par', 'pour', 'sur', 'the', 'to', 'un', 'una',
    'une', 'with', 'y', 'and',
  };

  /// Unités / mesures fréquentes (capacité, dimension, électrique…).
  static const Set<String> _units = {
    'l', 'ml', 'cl', 'dl', 'g', 'kg', 'mg', 'oz', 'lb',
    'm', 'cm', 'mm', 'km', 'in', 'ft',
    'w', 'wh', 'kw', 'v', 'a', 'ah', 'mah', 'hz',
    'go', 'mo', 'ko', 'gb', 'mb', 'tb',
    'pcs', 'pc', 'x',
  };

  /// Qualificatifs d’usage / état peu susceptibles d’être l’objet désigné.
  static const Set<String> _modifierLexemes = {
    'sans', 'fil', 'nouveau', 'neuve', 'neuf', 'old', 'new', 'used',
    'portable', // souvent qualificatif (« perceuse portable ») — tête ailleurs
    'instantane', 'instantanee', 'liquide', 'solide', 'externe', 'interne',
    'electrique', 'acoustique', 'wireless', 'rechargeable',
  };

  static void _ensureIndex() {
    if (_byNormalized != null) return;
    final by = <String, List<InventoryIconEntry>>{};
    final phrases = <(String, InventoryIconEntry)>[];
    final vocabSeeds = <String>[];
    for (final entry in InventoryIconDictionary.entries) {
      final norm = normalize(entry.term);
      if (norm.isEmpty) continue;
      by.putIfAbsent(norm, () => <InventoryIconEntry>[]).add(entry);
      if (norm.contains(' ')) {
        phrases.add((norm, entry));
      } else {
        vocabSeeds.add(norm);
      }
    }
    phrases.sort((a, b) {
      final words = b.$1.split(' ').length.compareTo(a.$1.split(' ').length);
      if (words != 0) return words;
      return b.$2.priority.compareTo(a.$2.priority);
    });
    _byNormalized = by;
    _phrases = phrases;
    if (!_linguisticsSeeded) {
      TitleLinguistics.seedVocabulary(vocabSeeds);
      _linguisticsSeeded = true;
    }
  }

  /// Délègue à [TitleLinguistics.normalize].
  static String normalize(String raw) => TitleLinguistics.normalize(raw);

  static bool _containsPhrase(String haystack, String phrase) {
    if (haystack == phrase) return true;
    if (!haystack.contains(phrase)) return false;
    final re = RegExp('(?:^|\\s)${RegExp.escape(phrase)}(?:\\s|\$)');
    return re.hasMatch(haystack);
  }

  static bool _isUnitToken(String token) => _units.contains(token);

  static bool _isStopword(String token) => _stopwords.contains(token);

  static bool _isMeasureToken(String token) {
    if (_isUnitToken(token)) return true;
    if (RegExp(r'^\d+$').hasMatch(token)) return true;
    // 45l, 65w, 2go…
    final m = RegExp(r'^(\d+)([a-z]+)$').firstMatch(token);
    if (m != null && _units.contains(m.group(2))) return true;
    return false;
  }

  /// Rôles des jetons de surface pour la sémantique.
  static List<_TokenRole> _rolesFor(
    TitleInterpretation interpretation,
  ) {
    final tokens = interpretation.surfaceTokens;
    final roles = <_TokenRole>[];
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      final prev = i > 0 ? tokens[i - 1] : null;
      if (_isStopword(t)) {
        roles.add(_TokenRole.stop);
      } else if (_isMeasureToken(t) ||
          (_isUnitToken(t) && prev != null && RegExp(r'^\d').hasMatch(prev))) {
        roles.add(_TokenRole.measure);
      } else if (interpretation.protectedTokens.contains(t) ||
          _looksModelLike(t)) {
        roles.add(_TokenRole.secondary);
      } else if (_modifierLexemes.contains(t)) {
        roles.add(_TokenRole.modifier);
      } else {
        roles.add(_TokenRole.content);
      }
    }
    // Complément après de/of/d : usage / contenu / destination → secondaire
    // sauf si une expression multi-mot le lexicalise plus loin.
    for (var i = 0; i < tokens.length - 1; i++) {
      if (tokens[i] == 'de' ||
          tokens[i] == 'd' ||
          tokens[i] == 'of' ||
          tokens[i] == 'del') {
        if (roles[i + 1] == _TokenRole.content) {
          roles[i + 1] = _TokenRole.complement;
        }
      }
    }
    return roles;
  }

  static bool _looksModelLike(String token) =>
      RegExp(r'\d').hasMatch(token) || token.length <= 2;

  static String? resolveKey({
    required String name,
    required NodeType type,
    String? manualKey,
  }) {
    if (manualKey != null &&
        manualKey.isNotEmpty &&
        InventoryIconCatalog.isKnown(manualKey)) {
      return manualKey;
    }
    _ensureIndex();
    // Stabilité : jamais de pont Hunspell ici.
    final interpretation = TitleLinguistics.interpret(
      name,
      includeDisplayOrthography: false,
    );
    final norm = interpretation.normalized;
    if (norm.isEmpty) return null;

    final roles = _rolesFor(interpretation);
    final surface = interpretation.surfaceTokens;
    final surfaces = <String>{
      norm,
      if (interpretation.expandedNormalized.isNotEmpty)
        interpretation.expandedNormalized,
    };

    final candidates = <_Candidate>[];

    void consider(
      InventoryIconEntry entry, {
      required int matchWeight,
      required int anchorIndex,
      required bool phraseMatch,
    }) {
      final words = normalize(entry.term).split(' ').length;
      var score = entry.priority + matchWeight;
      if (entry.preferredType == type) score += 40;
      if (phraseMatch || words > 1) {
        score += 60 + (words * 25);
      }
      // Tête nominale : premier contenu non relégué.
      if (anchorIndex >= 0 &&
          anchorIndex < roles.length &&
          roles[anchorIndex] == _TokenRole.content) {
        score += 35;
        // Bonus de précocité (objet désigné souvent à gauche en FR/EN).
        score += (8 - anchorIndex).clamp(0, 8) * 3;
      } else if (anchorIndex >= 0 &&
          anchorIndex < roles.length &&
          roles[anchorIndex] == _TokenRole.complement) {
        // Usage / contenu / destination après « de » — nettement moins prioritaire.
        score -= 45;
      } else if (anchorIndex >= 0 &&
          anchorIndex < roles.length &&
          (roles[anchorIndex] == _TokenRole.modifier ||
              roles[anchorIndex] == _TokenRole.secondary)) {
        score -= 55;
      }
      candidates.add(
        _Candidate(
          entry: entry,
          score: score,
          anchorIndex: anchorIndex,
          phraseMatch: phraseMatch,
        ),
      );
    }

    // 1) Expressions composées lexicalisées (spécificité maximale).
    for (final (phrase, entry) in _phrases!) {
      for (final text in surfaces) {
        if (!_containsPhrase(text, phrase)) continue;
        final phraseTokens = phrase.split(' ');
        var anchor = surface.indexOf(TitleLinguistics.singularize(phraseTokens.first));
        if (anchor < 0) {
          // Chercher le premier jeton de la phrase dans la surface étendue.
          for (final pt in phraseTokens) {
            final idx = surface.indexOf(TitleLinguistics.singularize(pt));
            if (idx >= 0) {
              anchor = idx;
              break;
            }
          }
        }
        consider(
          entry,
          matchWeight: 80,
          anchorIndex: anchor < 0 ? 0 : anchor,
          phraseMatch: true,
        );
        break;
      }
    }

    // 2) Jetons mono-mot — ignorer stopwords / mesures.
    final by = _byNormalized!;
    final tokenIndexByForm = <String, int>{};
    for (var i = 0; i < surface.length; i++) {
      tokenIndexByForm.putIfAbsent(surface[i], () => i);
      final rawParts = norm.split(' ');
      if (i < rawParts.length) {
        tokenIndexByForm.putIfAbsent(rawParts[i], () => i);
      }
    }

    for (final token in interpretation.matchingTokens) {
      if (_isStopword(token) || _isMeasureToken(token)) continue;
      // « the » → thé : bloqué via stopword EN.
      final list = by[token];
      if (list == null) continue;
      final anchor = tokenIndexByForm[token] ??
          tokenIndexByForm[TitleLinguistics.singularize(token)] ??
          _anchorFromExpanded(token, interpretation, roles);
      // Ne pas laisser une marque seule élire une icône.
      if (anchor != null &&
          anchor >= 0 &&
          anchor < roles.length &&
          roles[anchor] == _TokenRole.secondary) {
        final hasOtherContent =
            roles.any((r) => r == _TokenRole.content || r == _TokenRole.complement);
        if (hasOtherContent) continue;
      }
      for (final entry in list) {
        if (normalize(entry.term).contains(' ')) continue;
        consider(
          entry,
          matchWeight: 10,
          anchorIndex: anchor ?? 0,
          phraseMatch: false,
        );
      }
    }

    if (candidates.isEmpty) return null;

    candidates.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      // À score égal : ancre plus à gauche (objet désigné).
      return a.anchorIndex.compareTo(b.anchorIndex);
    });

    final best = candidates.first;

    // Ambiguïté : deux concepts content distincts reliés par ou/or/et.
    if (_isCoordinatedAmbiguity(surface, roles, candidates, best)) {
      return null;
    }

    // Spécificité trompeuse : un mono-mot très générique ne bat pas une
    // expression multi-mot moins prioritaire mais ancrée — déjà géré par poids.
    // Si le meilleur score est faible et uniquement secondaire → abstention.
    if (best.score < 20 && !best.phraseMatch) return null;

    return best.entry.iconKey;
  }

  static int? _anchorFromExpanded(
    String token,
    TitleInterpretation interpretation,
    List<_TokenRole> roles,
  ) {
    final expanded = interpretation.expandedNormalized.split(' ');
    for (var i = 0; i < expanded.length; i++) {
      if (expanded[i] == token) return i < roles.length ? i : null;
    }
    return null;
  }

  static bool _isCoordinatedAmbiguity(
    List<String> surface,
    List<_TokenRole> roles,
    List<_Candidate> ranked,
    _Candidate best,
  ) {
    final hasCoordinator = surface.any((t) => t == 'ou' || t == 'or');
    if (!hasCoordinator) return false;

    final contentKeys = <String>{};
    for (final c in ranked) {
      if (c.anchorIndex < 0 || c.anchorIndex >= roles.length) continue;
      if (roles[c.anchorIndex] != _TokenRole.content) continue;
      if (c.score < 40) continue;
      contentKeys.add(c.entry.iconKey);
      if (contentKeys.length >= 2) return true;
    }
    return false;
  }

  static InventoryIconSpec specFor({
    required String name,
    required NodeType type,
    String? manualKey,
  }) {
    final key = resolveKey(name: name, type: type, manualKey: manualKey);
    return InventoryIconCatalog.specFor(key) ??
        InventoryIconCatalog.genericSpec(type);
  }

  static InventoryIconSpec specForNode(InventoryNode node) => specFor(
    name: node.name,
    type: node.type,
    manualKey: node.iconKey,
  );

  /// Police uniquement ; les SVG originales utilisent [specFor].
  static IconData resolve({
    required String name,
    required NodeType type,
    String? manualKey,
  }) {
    final spec = specFor(name: name, type: type, manualKey: manualKey);
    return switch (spec) {
      InventoryFontIconSpec(:final data) => data,
      InventorySvgIconSpec() => InventoryIconCatalog.genericFor(type),
    };
  }

  static IconData iconForNode(InventoryNode node) => resolve(
    name: node.name,
    type: node.type,
    manualKey: node.iconKey,
  );
}

enum _TokenRole {
  stop,
  measure,
  secondary,
  modifier,
  complement,
  content,
}

class _Candidate {
  const _Candidate({
    required this.entry,
    required this.score,
    required this.anchorIndex,
    required this.phraseMatch,
  });

  final InventoryIconEntry entry;
  final int score;
  final int anchorIndex;
  final bool phraseMatch;
}
