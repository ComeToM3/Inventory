// ignore_for_file: avoid_print
/// Sonde pour validation manuelle V4-09-c2.
/// Préférer : `flutter test test/core/domain/title_linguistics_sondage_test.dart`
/// (ce script suppose un contexte package Flutter ; `dart run` seul peut échouer).
import 'dart:io';

import 'package:inventory/core/domain/title_linguistics.dart';
import 'package:inventory/core/icons/inventory_icon_dictionary.dart';
import 'package:inventory/core/icons/inventory_icon_resolver.dart';
import 'package:inventory/core/domain/inventory_models.dart';

import '../test/helpers/qualification_output.dart';

void main() {
  final seeds = <String>[];
  for (final e in InventoryIconDictionary.entries) {
    final n = TitleLinguistics.normalize(e.term);
    if (n.isNotEmpty && !n.contains(' ')) seeds.add(n);
  }
  TitleLinguistics.seedVocabulary(seeds);

  const titles = <String>[
    'Guitare acoustique Yamaha',
    'Café instantané noisette',
    'Perceuse sans fil DeWalt',
    'Sac de randonnée 45 L',
    'Câble de recharge USB-C',
    'Livre de gestion',
    'Ordinateur',
    'ordi',
    'percuse sans fil',
    'telehone',
    'Cafe insta noisette attendre promotion',
    'Stock choco liquide',
    'Sucre',
    "L'ordinateur portable",
    'livres',
    'sac de rando 45L',
    'Guitar action aprendre so easy ultimate guitar',
    'Livre gestiion sorir et feî’ete pour qec a venir',
  ];

  final out = StringBuffer();
  out.writeln('titre_original\tnormalized\texpanded\tmatching_tokens\ticon_key');
  for (final title in titles) {
    final i = TitleLinguistics.interpret(title);
    final key = InventoryIconResolver.resolveKey(
      name: title,
      type: NodeType.item,
    );
    out.writeln(
      '${_esc(title)}\t${i.normalized}\t${i.expandedNormalized}\t'
      '${i.matchingTokens.join(" | ")}\t${key ?? ""}',
    );
  }

  final file = qualificationOutputFile(
    'docs/rapport-v4/_v4-09-c2/sondage-interpretation.tsv',
  );
  file.writeAsStringSync(out.toString());
  stdout.write(out.toString());
  stderr.writeln('Wrote ${file.path}');
}

String _esc(String s) => s.replaceAll('\t', ' ').replaceAll('\n', ' ');
