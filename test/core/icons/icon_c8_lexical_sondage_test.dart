import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/title_linguistics.dart';
import 'package:inventory/core/icons/inventory_icon_resolver.dart';

import '../../helpers/qualification_output.dart';

/// Sondage c8 : désignations auparavant absentes / minces.
void main() {
  test('génère sondage-couverture-lexicale-c8.tsv', () {
    const rows = <(String, NodeType, String)>[
      // Non-régression c5–c7
      ('Perceuse sans fil DeWalt', NodeType.item, 'drill'),
      ('Cafetière', NodeType.item, 'coffee_maker'),
      ('Chargeur USB-C', NodeType.item, 'charger'),
      ('Sac de randonnée 45 L', NodeType.item, 'hiking_pack'),
      ('Tapis de yoga', NodeType.item, 'yoga_mat'),
      // Nouvelles désignations c8
      ('Laveuse', NodeType.item, 'wash'),
      ('Frigidaire', NodeType.item, 'fridge'),
      ('Thermopompe', NodeType.item, 'ac_unit'),
      ('Cell', NodeType.item, 'smartphone'),
      ('Tuque', NodeType.item, 'beanie'),
      ('Corde d\'extension', NodeType.item, 'extension_cord'),
      ('Liqueur douce', NodeType.item, 'soda_can'),
      ('Panier à linge', NodeType.itemContainer, 'hamper'),
      ('Coupe-ongles', NodeType.item, 'nail_clipper'),
      ('Trottinette', NodeType.item, 'scooter'),
      ('Câble HDMI', NodeType.item, 'hdmi_cable'),
      ('Radio-réveil', NodeType.item, 'radio_clock'),
      ('Balado', NodeType.item, 'lu_podcast'),
      ('Chariot élévateur', NodeType.item, 'lu_forklift'),
      ('Toque de chef', NodeType.item, 'lu_chef_hat'),
      ('Antenne parabolique', NodeType.item, 'lu_satellite_dish'),
      ('Chaise berceuse', NodeType.item, 'lu_rocking_chair'),
      ('Prothèse auditive', NodeType.item, 'hearing_aid'),
      ('Ketchup', NodeType.item, 'ketchup'),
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
        qualificationOutputFile('docs/rapport-v4/_v4-09-c8/sondage-couverture-lexicale.tsv');
    out.writeAsStringSync(buf.toString());
    expect(out.existsSync(), isTrue);

    expect(
      InventoryIconResolver.resolveKey(name: 'Laveuse', type: NodeType.item),
      'wash',
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'Tuque', type: NodeType.item),
      'beanie',
    );
    expect(
      InventoryIconResolver.resolveKey(name: 'Ketchup', type: NodeType.item),
      'ketchup',
    );
    expect(
      InventoryIconResolver.resolveKey(
        name: 'Sac de randonnée 45 L',
        type: NodeType.item,
      ),
      'hiking_pack',
    );
  });
}
