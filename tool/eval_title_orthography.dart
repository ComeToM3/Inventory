// ignore_for_file: avoid_print
// Host-side corpus probe for V3-03-C. Not a permanent automated test suite.
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

final exact = <String>{};
final uniqueFolded = <String, String>{};
final preferred = <String, String>{};

String fold(String input) {
  const map = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ý': 'y', 'ÿ': 'y', 'ñ': 'n', 'ç': 'c',
  };
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final ch in lower.split('')) {
    buffer.write(map[ch] ?? ch);
  }
  return buffer.toString().replaceAll('œ', 'oe').replaceAll('æ', 'ae');
}

Set<String> edits(String word) {
  const letters = 'abcdefghijklmnopqrstuvwxyz';
  final out = <String>{};
  for (var i = 0; i < word.length; i++) {
    out.add(word.substring(0, i) + word.substring(i + 1));
    for (final ch in letters.split('')) {
      out.add(word.substring(0, i) + ch + word.substring(i + 1));
      out.add(word.substring(0, i) + ch + word.substring(i));
    }
  }
  for (final ch in letters.split('')) {
    out.add(word + ch);
  }
  for (var i = 0; i < word.length - 1; i++) {
    out.add(
      word.substring(0, i) + word[i + 1] + word[i] + word.substring(i + 2),
    );
  }
  out.remove(word);
  out.remove('');
  return out;
}

String presentWord(String word) {
  if (word.trim().isEmpty) return word;
  if (word != word.toLowerCase()) return word;
  if (word.isEmpty) return word;
  return word[0].toUpperCase() + word.substring(1);
}

String correctToken(String token) {
  if (token.length < 4 ||
      token != token.toLowerCase() ||
      token.contains('-') ||
      RegExp(r'\d').hasMatch(token)) {
    return token;
  }
  final low = token.toLowerCase();
  final key = fold(low);
  final pref = preferred[key];
  if (pref != null) return pref;
  if (exact.contains(low)) return low;
  final accent = uniqueFolded[key];
  if (accent != null && fold(accent) == key) return accent;
  String? hit;
  for (final candidate in edits(key)) {
    final surface = uniqueFolded[candidate];
    if (surface == null) continue;
    if (hit == null) {
      hit = surface;
    } else if (fold(hit) != fold(surface)) {
      return low;
    }
  }
  return hit ?? low;
}

String display(String name) {
  final buffer = StringBuffer();
  for (final match in RegExp(r'\s+|\S+').allMatches(name)) {
    final part = match.group(0)!;
    if (part.trim().isEmpty) {
      buffer.write(part);
    } else {
      buffer.write(presentWord(correctToken(part)));
    }
  }
  return buffer.toString();
}

void load(String stemsPath, String preferredPath) {
  for (final line in File(preferredPath).readAsLinesSync()) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    final parts = trimmed.split('\t');
    if (parts.length == 2) preferred[parts[0]] = parts[1];
  }
  final raw = gzip.decode(File(stemsPath).readAsBytesSync());
  final text = utf8.decode(raw);
  final buckets = <String, List<String>>{};
  for (final line in text.split('\n')) {
    final stem = line.trim();
    if (stem.isEmpty) continue;
    exact.add(stem.toLowerCase());
    final key = fold(stem);
    final bucket = buckets.putIfAbsent(key, () => <String>[]);
    if (!bucket.contains(stem)) bucket.add(stem);
  }
  for (final surface in preferred.values) {
    exact.add(surface.toLowerCase());
    final key = fold(surface);
    final bucket = buckets.putIfAbsent(key, () => <String>[]);
    if (!bucket.contains(surface)) bucket.insert(0, surface);
  }
  for (final entry in buckets.entries) {
    final pref = preferred[entry.key];
    if (pref != null) {
      uniqueFolded[entry.key] = pref;
    } else if (entry.value.length == 1) {
      uniqueFolded[entry.key] = entry.value.first;
    }
  }
}

void main() {
  final root = Directory.current.path.contains('tool')
      ? Directory.current.parent.path
      : Directory.current.path;
  final stems = '$root/assets/spelling/stems.txt.gz';
  final prefs = '$root/assets/spelling/preferred.txt';
  final t0 = DateTime.now();
  load(stems, prefs);
  final loadMs = DateTime.now().difference(t0).inMilliseconds;
  print('LOAD_MS $loadMs stems=${exact.length} unique=${uniqueFolded.length}');

  final cases = <(String, String, String)>[
    // input, expected-ish, class
    ('sac de campig', 'Sac De Camping', 'want'),
    ('boite de randonee', 'Boîte De Randonnée', 'want'),
    ('baterie externe', 'Batterie Externe', 'want'),
    ('cuchilo de cocina', 'Cuchillo De Cocina', 'want'),
    ('cosina', 'Cocina', 'want'),
    ('samsng monitor', 'Samsung Monitor', 'want'),
    ('phillps', 'Phillips', 'want'),
    ('materiel de camping', 'Matériel De Camping', 'want'),
    ('recepteur bluetooth', 'Récepteur Bluetooth', 'want'),
    ('iPhone 12 mini', 'iPhone 12 mini', 'preserve'),
    ('USB-C 65W', 'USB-C 65W', 'preserve'),
    ('tente MSR Hubba Hubba', 'Tente MSR Hubba Hubba', 'preserve'),
    ('DeWalt DCD791', 'DeWalt DCD791', 'preserve'),
    ('RTX 4060 Ti', 'RTX 4060 Ti', 'preserve'),
    ('cable HDMI', 'Cable HDMI', 'accent-or-keep'),
    ('monitor LG', 'Monitor LG', 'preserve'),
    ('lampe de poche', 'Lampe De Poche', 'preserve'),
    ('tienda de camping', 'Tienda De Camping', 'preserve'),
    ('knive', 'Knive', 'ambiguous-keep'),
    ('gazole', 'Gazole', 'preserve'),
    ('sac a dos', 'Sac A Dos', 'short-keep'),
    ('vis inox m6x20', 'Vis Inox m6x20', 'preserve'),
    // independent hold-out
    ('tournevis cruciforme', 'Tournevis Cruciforme', 'preserve'),
    ('bidon deau', 'Bidon Deau', 'ambiguous-or-want'),
    ('marteau de mecanicien', 'Marteau De Mécanicien', 'want'),
    ('ordenador portatil', 'Ordenador Portátil', 'want'),
    ('mochila impermeable', 'Mochila Impermeable', 'preserve'),
    ('flashligt', 'Flashlight', 'want'),
    ('helment', 'Helmet', 'want'),
    ('couteu', 'Couteau', 'want'),
  ];

  var ok = 0;
  var wrong = 0;
  var keptMiss = 0;
  final timings = <int>[];
  for (final (input, expected, kind) in cases) {
    final sw = Stopwatch()..start();
    final got = display(input);
    sw.stop();
    timings.add(sw.elapsedMicroseconds);
    final match = got == expected;
    if (match) {
      ok++;
      print('OK [$kind] "$input" -> "$got"');
    } else if (kind == 'preserve' ||
        kind == 'ambiguous-keep' ||
        kind == 'short-keep' ||
        kind == 'accent-or-keep' ||
        kind == 'ambiguous-or-want') {
      if (got.toLowerCase() == input.split(' ').map((w) {
            if (w != w.toLowerCase() || w.contains('-') || RegExp(r'\d').hasMatch(w)) {
              return w;
            }
            return presentWord(w.toLowerCase());
          }).join(' ').toLowerCase() ||
          got == expected) {
        // soft
      }
      print('DIFF [$kind] "$input" -> "$got" (ref "$expected")');
      if (kind.startsWith('want')) {
        keptMiss++;
      }
    } else {
      print('MISS [$kind] "$input" -> "$got" (ref "$expected")');
      // Count as wrong only if we changed identity badly
      final changed = got.toLowerCase() !=
          input
              .split(' ')
              .map((w) => presentWord(w == w.toLowerCase() ? w : w).toLowerCase())
              .join(' ');
      // simpler: if got differs from title-case-only of input and from expected
      final titleOnly = input
          .split(' ')
          .map((w) => presentWord(w))
          .join(' ');
      if (got != titleOnly && got != expected) {
        wrong++;
        print('  !! possible bad correction');
      } else {
        keptMiss++;
      }
    }
  }
  timings.sort();
  print('SUMMARY ok=$ok kept_or_diff=$keptMiss wrong_flagged=$wrong');
  print(
    'TIMING_US min=${timings.first} p50=${timings[timings.length ~/ 2]} '
    'max=${timings.last} n=${timings.length}',
  );

  // Batch of 200 synthetic short titles
  final batch = [
    for (var i = 0; i < 50; i++) ...[
      'sac de campig',
      'baterie externe',
      'iPhone 12 mini',
      'cuchilo de cocina',
    ],
  ];
  final b0 = DateTime.now();
  for (final t in batch) {
    display(t);
  }
  final batchMs = DateTime.now().difference(b0).inMicroseconds / batch.length;
  print('BATCH_AVG_US ${batchMs.toStringAsFixed(1)}');
}
