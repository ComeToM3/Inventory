import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/title_linguistics.dart';
import 'package:inventory/core/icons/inventory_icon_resolver.dart';

import '../../helpers/qualification_output.dart';

/// Sondage c10 : corrections sémantiques finales + rétablissements.
void main() {
  test('génère sondage-consolidation-c10.tsv', () {
    const rows = <(String, NodeType, String)>[
      ('Hache à bois', NodeType.item, 'hand_saw'),
      ('Cognée', NodeType.item, 'hand_saw'),
      ('Scie égoïne', NodeType.item, 'hand_saw'),
      ('Ventilateur sur pied', NodeType.item, 'air'),
      ('Ventilateur de plafond', NodeType.item, 'ceiling_fan'),
      ('Ciseaux à ongles', NodeType.item, 'scissors'),
      ('Coupe-ongles', NodeType.item, 'nail_clipper'),
      ('Épinglette', NodeType.item, 'badge'),
      ('Épinette', NodeType.item, 'lu_tree_pine'),
      ('Roman', NodeType.item, 'menu_book'),
      ('Ouvrage', NodeType.item, 'book'),
      ('HomePod', NodeType.item, 'speaker'),
      ('Echo Dot', NodeType.item, 'speaker'),
      ('Pioche', NodeType.item, 'lu_pickaxe'),
      ('Scie circulaire', NodeType.item, 'circular_saw'),
    ];

    final buf = StringBuffer()
      ..writeln('titre\ttype\tnormalized\ticon_key\tattendu_doc');
    for (final (title, type, expected) in rows) {
      final norm = TitleLinguistics.normalize(title);
      final key =
          InventoryIconResolver.resolveKey(name: title, type: type) ?? '';
      buf.writeln('$title\t$type\t$norm\t$key\t$expected');
    }

    qualificationOutputFile('docs/rapport-v4/_v4-09-c10/sondage-consolidation.tsv')
        .writeAsStringSync(buf.toString());

    expect(
      InventoryIconResolver.resolveKey(
        name: 'Hache à bois',
        type: NodeType.item,
      ),
      'hand_saw',
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Scie égoïne',
        type: NodeType.item,
      ),
      'hand_saw',
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Scie égoïne',
        type: NodeType.item,
      ),
      isNot('circular_saw'),
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Télécommande universelle',
        type: NodeType.item,
      ),
      isNot('tv'),
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Ventilateur sur pied',
        type: NodeType.item,
      ),
      'air',
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Ciseaux à ongles',
        type: NodeType.item,
      ),
      'scissors',
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Épinglette',
        type: NodeType.item,
      ),
      'badge',
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'Roman', type: NodeType.item),
      'menu_book',
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'HomePod', type: NodeType.item),
      'speaker',
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'Pioche', type: NodeType.item),
      'lu_pickaxe',
    );
  });
}
