import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/environment/environment_catalog.dart';
import 'package:inventory/core/environment/environment_constitution.dart';
import 'package:inventory/core/environment/environment_links.dart';

/// V4-REF-19 / 19-C1 / 20 — règle de constitution, indépendante des
/// données (ENV-02/03) : un nom ne prouve un lieu que sur un nœud de la
/// nature attendue.
void main() {
  final fridge = EnvironmentCatalog.byId('fridge')!;

  PlaceResolution resolve(
    List<({String id, String name})> candidates, {
    EnvironmentLinks links = EnvironmentLinks.empty,
    InventorySpace space = InventorySpace.stock,
    NodeType type = NodeType.itemContainer,
    NodeType? nature,
  }) => EnvironmentConstitution.resolve(
    place: fridge,
    space: space,
    links: links,
    candidates: [
      for (final c in candidates) (id: c.id, name: c.name, type: type),
    ],
    nature: nature,
  );

  test('V4-REF-20 : homonyme d’une autre nature : signalé, jamais adopté', () {
    expect(fridge.type, NodeType.itemContainer);
    expect(
      resolve([(id: 'f', name: 'Frigo')], type: NodeType.location),
      isA<PlaceAmbiguous>(),
    );
    expect(
      resolve([(id: 'f', name: 'Frigo')], type: NodeType.item),
      isA<PlaceAmbiguous>(),
    );
  });

  test('V4-REF-20 : nature attendue explicite (propagation)', () {
    final resolution = resolve(
      [(id: 'f', name: 'Frigo')],
      type: NodeType.location,
      nature: NodeType.location,
    );
    expect((resolution as PlaceAdopted).nodeId, 'f');
  });

  test('V4-REF-20 : homonymes de natures mêlées : ambigu', () {
    final candidates = [
      (id: 'a', name: 'Frigo', type: NodeType.itemContainer),
      (id: 'b', name: 'Frigo', type: NodeType.location),
    ];
    expect(
      EnvironmentConstitution.resolve(
        place: fridge,
        space: InventorySpace.stock,
        links: EnvironmentLinks.empty,
        candidates: candidates,
      ),
      isA<PlaceAmbiguous>(),
    );
  });

  test('aucun représentant : à créer', () {
    expect(resolve([(id: 'c', name: 'Cave')]), isA<PlaceToCreate>());
  });

  test('homonyme unique (synonyme, casse) : adopté', () {
    final resolution = resolve([(id: 'f', name: 'FRIGO')]);
    expect(resolution, isA<PlaceAdopted>());
    expect((resolution as PlaceAdopted).nodeId, 'f');
  });

  test('plusieurs homonymes : ambigu', () {
    expect(
      resolve([
        (id: 'a', name: 'Frigo'),
        (id: 'b', name: 'Réfrigérateur'),
      ]),
      isA<PlaceAmbiguous>(),
    );
  });

  test('lien enregistré, même caduc : conservé, jamais recréé', () {
    final links = EnvironmentLinks.empty.linking(
      InventorySpace.stock,
      'fridge',
      'deleted',
    );
    expect(resolve(const [], links: links), isA<PlaceKept>());
  });

  test('les liens d’un espace n’engagent pas l’autre', () {
    final links = EnvironmentLinks.empty.linking(
      InventorySpace.stock,
      'fridge',
      'x',
    );
    expect(
      resolve(const [], links: links, space: InventorySpace.goods),
      isA<PlaceToCreate>(),
    );
  });

  test('candidat déjà lié à un autre lieu : écarté', () {
    final links = EnvironmentLinks.empty.linking(
      InventorySpace.stock,
      'pantry',
      'f',
    );
    expect(
      resolve([(id: 'f', name: 'Frigo')], links: links),
      isA<PlaceToCreate>(),
    );
  });
}
