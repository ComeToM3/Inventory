import '../domain/inventory_models.dart';
import 'environment_catalog.dart';
import 'environment_links.dart';

/// How a catalogue place is established in one space (ENV-02/03).
sealed class PlaceResolution {
  const PlaceResolution();
}

/// A link is already recorded, even to a since-deleted node: the user's
/// arrangement prevails, nothing is recreated.
final class PlaceKept extends PlaceResolution {
  const PlaceKept();
}

/// The unique available candidate naming the place stands for it
/// ([EnvironmentConstitution.uniting]).
final class PlaceAdopted extends PlaceResolution {
  const PlaceAdopted(this.nodeId);

  final String nodeId;
}

/// Several candidates name the place, or a node of another nature bears
/// its name: never chosen between, nothing doubled.
final class PlaceAmbiguous extends PlaceResolution {
  const PlaceAmbiguous();
}

/// Nothing stands for the place yet: a node is to be created.
final class PlaceToCreate extends PlaceResolution {
  const PlaceToCreate();
}

/// Constitution rule shared by the base structures of every space and the
/// continuity between them. Pure: it decides from the links and the
/// candidates of the space, the engine applies the decision in its
/// transaction.
abstract final class EnvironmentConstitution {
  /// [candidates] are the active nodes directly under the node of the
  /// place's catalogue parent in [space] (homonyms in other branches are
  /// distinct places). A node already standing for another identity counts
  /// only if the two can be one ([uniting]). A name proves the place only
  /// on a node of the expected [nature] (by default the place's): a
  /// location never stands for a goods container, nor the reverse.
  static PlaceResolution resolve({
    required CataloguePlace place,
    required InventorySpace space,
    required EnvironmentLinks links,
    required Iterable<({String id, String name, NodeType type})> candidates,
    NodeType? nature,
  }) {
    if (links.nodeFor(space, place.id) != null) return const PlaceKept();
    final expected = nature ?? place.type;
    final named = [
      for (final row in candidates)
        if (place.designates(row.name) &&
            uniting(links, space, place.id, row.id) != null)
          row,
    ];
    final fitting = [
      for (final row in named)
        if (row.type == expected) row.id,
    ];
    return switch (fitting.length) {
      0 when named.isEmpty => const PlaceToCreate(),
      1 when named.length == 1 => PlaceAdopted(fitting.single),
      _ => const PlaceAmbiguous(),
    };
  }

  /// Links once [nodeId] of [space] stands for the identity [key], and that
  /// identity's key afterwards. A node already standing for another
  /// identity merges with it when they never stand for two nodes of a same
  /// space; the catalogue place's identity is kept. Null when they cannot
  /// be one: two catalogue places, or two distinct elements somewhere.
  static ({EnvironmentLinks links, String key})? uniting(
    EnvironmentLinks links,
    InventorySpace space,
    String key,
    String nodeId,
  ) {
    final current = links.placeOf(space, nodeId);
    if (current == null) {
      if (links.nodeFor(space, key) != null) return null;
      return (links: links.linking(space, key, nodeId), key: key);
    }
    if (current == key) return (links: links, key: key);
    final keyIsPlace = EnvironmentCatalog.byId(key) != null;
    final currentIsPlace = EnvironmentCatalog.byId(current) != null;
    if (keyIsPlace && currentIsPlace) return null;
    final keep = currentIsPlace ? current : key;
    final merged = links.merging(keep, keep == key ? current : key);
    return merged == null ? null : (links: merged, key: keep);
  }
}
