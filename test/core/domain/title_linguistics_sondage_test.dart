import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/title_linguistics.dart';
import 'package:inventory/core/icons/inventory_icon_dictionary.dart';
import 'package:inventory/core/icons/inventory_icon_resolver.dart';

import '../../helpers/qualification_output.dart';

/// Produit l’annexe TSV de validation manuelle (v4-09-c2).
void main() {
  test('génère sondage-interpretation.tsv', () {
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

    final buf = StringBuffer()
      ..writeln(
        'titre_original\tnormalized\texpanded\tmatching_tokens\ticon_key',
      );
    for (final title in titles) {
      final i = TitleLinguistics.interpret(title);
      final key = InventoryIconResolver.resolveKey(
        name: title,
        type: NodeType.item,
      );
      buf.writeln(
        '${title.replaceAll('\t', ' ')}\t${i.normalized}\t'
        '${i.expandedNormalized}\t${i.matchingTokens.join(' | ')}\t'
        '${key ?? ''}',
      );
    }

    final out =
        qualificationOutputFile('docs/rapport-v4/_v4-09-c2/sondage-interpretation.tsv');
    out.writeAsStringSync(buf.toString());
    expect(out.existsSync(), isTrue);
    expect(out.readAsStringSync(), contains('ordi'));
  });
}
