import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Offline title orthography for display only.
///
/// Loads free Hunspell stems (fr/en/es), protects intentional graphies, and
/// applies a correction only when a single accent or Damerau-Levenshtein-1
/// candidate exists across the combined lexicons.
final class TitleOrthography extends ChangeNotifier {
  TitleOrthography._();

  static final TitleOrthography instance = TitleOrthography._();

  static const stemsAsset = 'assets/spelling/stems.txt.gz';
  static const preferredAsset = 'assets/spelling/preferred.txt';
  static const maxCacheEntries = 256;
  static const minCorrectableLength = 4;

  final Set<String> _exact = <String>{};
  final Map<String, String> _uniqueFolded = {};
  final Map<String, String> _preferred = {};
  final LinkedHashMap<String, String> _cache = LinkedHashMap();

  bool _loaded = false;
  bool _loading = false;
  Object? _loadError;
  Duration? lastLoadDuration;
  int stemCount = 0;
  int uniqueFoldedCount = 0;

  bool get isReady => _loaded;
  Object? get loadError => _loadError;

  /// Loads dictionaries once. Safe to call repeatedly.
  Future<void> ensureLoaded({AssetBundle? bundle}) async {
    if (_loaded || _loading) return;
    _loading = true;
    final started = DateTime.now();
    try {
      final assetBundle = bundle ?? rootBundle;
      final preferredRaw = await assetBundle.loadString(preferredAsset);
      for (final line in preferredRaw.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        final parts = trimmed.split('\t');
        if (parts.length != 2) continue;
        _preferred[parts[0].trim()] = parts[1].trim();
      }

      final bytes = await assetBundle.load(stemsAsset);
      final raw = gzipDecode(bytes.buffer.asUint8List());
      final text = utf8.decode(raw, allowMalformed: true);
      final foldedBuckets = <String, List<String>>{};
      var stems = 0;
      for (final line in text.split('\n')) {
        final stem = line.trim();
        if (stem.isEmpty) continue;
        stems++;
        _exact.add(stem.toLowerCase());
        final key = fold(stem);
        final bucket = foldedBuckets.putIfAbsent(key, () => <String>[]);
        if (!bucket.contains(stem)) bucket.add(stem);
      }
      for (final surface in _preferred.values) {
        _exact.add(surface.toLowerCase());
        final key = fold(surface);
        final bucket = foldedBuckets.putIfAbsent(key, () => <String>[]);
        if (!bucket.contains(surface)) bucket.insert(0, surface);
      }
      for (final entry in foldedBuckets.entries) {
        final preferred = _preferred[entry.key];
        if (preferred != null) {
          _uniqueFolded[entry.key] = preferred;
          continue;
        }
        if (entry.value.length == 1) {
          _uniqueFolded[entry.key] = entry.value.first;
        }
      }
      stemCount = stems;
      uniqueFoldedCount = _uniqueFolded.length;
      _loaded = true;
      lastLoadDuration = DateTime.now().difference(started);
      _loadError = null;
      debugPrint(
        'TitleOrthography ready in ${lastLoadDuration!.inMilliseconds} ms '
        '(stems=$stemCount uniqueFolded=$uniqueFoldedCount)',
      );
      notifyListeners();
    } catch (error) {
      _loadError = error;
      _loaded = false;
    } finally {
      _loading = false;
    }
  }

  /// Spelling pass used by [InventoryName.display]. Typography stays separate.
  String correctTitle(String name) {
    if (!_loaded || name.isEmpty) return name;
    final cached = _cache[name];
    if (cached != null) {
      _cache.remove(name);
      _cache[name] = cached;
      return cached;
    }
    final buffer = StringBuffer();
    for (final match in RegExp(r'\s+|\S+').allMatches(name)) {
      final part = match.group(0)!;
      if (part.trim().isEmpty) {
        buffer.write(part);
      } else {
        buffer.write(_correctToken(part));
      }
    }
    final result = buffer.toString();
    _putCache(name, result);
    return result;
  }

  /// True when [query] appears in the original or corrected display form.
  bool matchesQuery(String originalName, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (originalName.toLowerCase().contains(q)) return true;
    if (!_loaded) return false;
    return correctTitle(originalName).toLowerCase().contains(q);
  }

  String _correctToken(String token) {
    if (!_isCorrectable(token)) return token;
    final low = token.toLowerCase();
    final key = fold(low);

    final preferred = _preferred[key];
    if (preferred != null) return preferred;

    if (_exact.contains(low)) {
      return low;
    }

    final accent = _uniqueFolded[key];
    if (accent != null && fold(accent) == key) {
      return accent;
    }

    String? hit;
    for (final candidate in _edits(key)) {
      final surface = _uniqueFolded[candidate];
      if (surface == null) continue;
      if (hit == null) {
        hit = surface;
      } else if (fold(hit) != fold(surface)) {
        return low;
      }
    }
    return hit ?? low;
  }

  bool _isCorrectable(String token) {
    if (token.length < minCorrectableLength) return false;
    if (token != token.toLowerCase()) return false;
    if (token.contains('-')) return false;
    for (final code in token.codeUnits) {
      if (code >= 0x30 && code <= 0x39) return false;
    }
    return true;
  }

  void _putCache(String key, String value) {
    _cache[key] = value;
    while (_cache.length > maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
  }

  /// Latin diacritic fold used by the lexicon and edits.
  static String fold(String input) {
    final lower = input.toLowerCase();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final mapped = _foldRune[rune];
      if (mapped != null) {
        buffer.write(mapped);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString().replaceAll('œ', 'oe').replaceAll('æ', 'ae');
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

/// Gzip decode for Android/desktop asset payloads.
Uint8List gzipDecode(Uint8List data) {
  return Uint8List.fromList(GZipCodec().decode(data));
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
};
