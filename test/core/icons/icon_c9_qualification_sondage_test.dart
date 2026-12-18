import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/title_linguistics.dart';
import 'package:inventory/core/icons/inventory_icon_resolver.dart';

import '../../helpers/qualification_output.dart';

/// Sondage c9 : anomalies corrigées + non-régressions.
void main() {
  test('génère sondage-qualification-c9.tsv', () {
    const rows = <(String, NodeType, String)>[
      // Non-régressions
      ('Perceuse sans fil DeWalt', NodeType.item, 'drill'),
      ('Cafetière', NodeType.item, 'coffee_maker'),
      ('Chargeur USB-C', NodeType.item, 'charger'),
      ('Sac de randonnée 45 L', NodeType.item, 'hiking_pack'),
      ('Tapis de yoga', NodeType.item, 'yoga_mat'),
      ('Laveuse', NodeType.item, 'wash'),
      ('Frigidaire', NodeType.item, 'fridge'),
      ('Tuque', NodeType.item, 'beanie'),
      ('Ketchup', NodeType.item, 'ketchup'),
      ('Coupe-ongles', NodeType.item, 'nail_clipper'),
      // Accents / tirets (redondance retirée, reconnaissance conservée)
      ('cafetiere', NodeType.item, 'coffee_maker'),
      ('sac a dos de randonnee', NodeType.itemContainer, 'hiking_pack'),
      // Marques : le type d'objet prime ; marque seule ne force plus l'outil
      ('Perceuse Makita', NodeType.item, 'drill'),
      ('Aspirateur Dyson', NodeType.item, 'vacuum'),
      ('Chargeur MagSafe', NodeType.item, 'charger'),
      // Corrections sémantiques
      ('Soupe en conserve', NodeType.item, 'not_soup_kitchen'),
      ('Alto', NodeType.item, 'not_violin'),
    ];

    final buf = StringBuffer()
      ..writeln('titre\ttype\tnormalized\ticon_key\tattendu_doc');
    for (final (title, type, expectedDoc) in rows) {
      final norm = TitleLinguistics.normalize(title);
      final key =
          InventoryIconResolver.resolveKey(name: title, type: type) ?? '';
      buf.writeln('$title\t$type\t$norm\t$key\t$expectedDoc');
    }

    final out =
        qualificationOutputFile('docs/rapport-v4/_v4-09-c9/sondage-qualification.tsv');
    out.writeAsStringSync(buf.toString());

    expect(
      InventoryIconResolver.resolveKey(
        name: 'Perceuse sans fil DeWalt',
        type: NodeType.item,
      ),
      'drill',
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'cafetiere', type: NodeType.item),
      'coffee_maker',
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'Cafetière', type: NodeType.item),
      'coffee_maker',
    );
    // Marque seule : ne doit plus résoudre vers drill / vacuum
    expect(
      InventoryIconResolver.resolveKey(name: 'DeWalt', type: NodeType.item),
      isNot('drill'),
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'Dyson', type: NodeType.item),
      isNot('vacuum'),
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Soupe en conserve',
        type: NodeType.item,
      ),
      isNot('soup_kitchen'),
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'Alto', type: NodeType.item),
      isNot('instrument_violin'),
    );
  });
}
