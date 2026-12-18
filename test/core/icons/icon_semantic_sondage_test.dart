import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/title_linguistics.dart';
import 'package:inventory/core/icons/inventory_icon_resolver.dart';

import '../../helpers/qualification_output.dart';

/// Annexe de validation manuelle V4-09-c3.
void main() {
  test('génère sondage-resolution-semantique.tsv', () {
    const rows = <(String, NodeType, String)>[
      // titre, type, note attendue (documentation, non assertée exhaustivement)
      ('Guitare acoustique Yamaha', NodeType.item, 'guitar'),
      ('Café instantané noisette', NodeType.item, 'local_cafe'),
      ('Perceuse sans fil DeWalt', NodeType.item, 'drill'),
      ('Sac de randonnée 45 L', NodeType.item, 'hiking_pack'),
      ('Câble de recharge USB-C', NodeType.item, 'cable'),
      ('Livre de gestion', NodeType.item, 'menu_book'),
      ('Ordinateur', NodeType.item, 'computer'),
      ('Boîte à outils', NodeType.itemContainer, 'toolbox'),
      ('sac a dos Osprey', NodeType.itemContainer, 'backpack'),
      ('Sac de couchage', NodeType.item, 'sleeping_bag'),
      ('Telephone ou ordinateur', NodeType.item, '(abstention)'),
      ('ordi', NodeType.item, 'computer'),
      ('percuse sans fil', NodeType.item, 'drill'),
      ('Stock choco liquide', NodeType.item, 'chocolate'),
      ('Cafe insta noisette attendre promotion', NodeType.item, 'local_cafe'),
      ('Huile d\'olive', NodeType.item, 'oil'),
      ('The box', NodeType.itemContainer, 'not tea'),
      ('Chargeur USB-C', NodeType.item, 'charger'),
      ('Cafetière', NodeType.item, 'coffee_maker'),
      ('Café', NodeType.item, 'local_cafe'),
      ('Bouilloire', NodeType.item, 'kettle'),
      ('Grille-pain', NodeType.item, 'toaster'),
      ('Multiprise', NodeType.item, 'power_strip'),
      ('Tapis de yoga', NodeType.item, 'yoga_mat'),
      ('Fauteuil roulant', NodeType.item, 'wheelchair'),
      ('Frigo', NodeType.item, 'fridge'),
      ('Machine à laver', NodeType.item, 'wash'),
      ('Micro-ondes', NodeType.item, 'microwave'),
      ('Extincteur', NodeType.item, 'fire_extinguisher'),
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
        qualificationOutputFile('docs/rapport-v4/_v4-09-c7/sondage-resolution-automatique.tsv');
    out.writeAsStringSync(buf.toString());
    expect(out.existsSync(), isTrue);

    // Ancres de non-régression documentées.
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Sac de randonnée 45 L',
        type: NodeType.item,
      ),
      'hiking_pack',
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Telephone ou ordinateur',
        type: NodeType.item,
      ),
      isNull,
    );
    expect(TitleLinguistics.normalize('Sac de randonnée 45 L'), contains(' l'));
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Tapis de yoga',
        type: NodeType.item,
      ),
      'yoga_mat',
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Cafetière',
        type: NodeType.item,
      ),
      'coffee_maker',
    );
  });
}
