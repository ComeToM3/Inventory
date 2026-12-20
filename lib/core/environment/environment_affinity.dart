import '../domain/inventory_models.dart';
import '../icons/inventory_icon_resolver.dart';
import 'environment_catalog.dart';

/// Where an object usually lives, from the concept the icon resolver elects
/// for its name (LIN-03/04): no second semantic analysis of titles.
///
/// The resolver's abstentions (ambiguous coordination, unknown term) give no
/// suggestion. A suggestion never decides: the user keeps the space, the
/// location and the final validation; only an unambiguous best match is
/// preselected (ENV-04).
abstract final class EnvironmentAffinity {
  // Place kinds (CataloguePlace.kind), most likely first.
  static const _office = [
    'office',
    'desk',
    'workspace',
    'administration',
    'secretariat',
  ];
  static const _provisions = [
    'pantry',
    'kitchen',
    'breakroom',
    'stockroom',
    'warehouse',
  ];
  static const _fresh = ['fridge', 'kitchen', 'breakroom', 'pantry'];
  static const _hygiene = ['bathroom', 'stockroom', 'storage'];
  static const _upkeep = ['laundry', 'maintenance', 'stockroom', 'storage'];
  static const _tools = ['tools', 'workshop', 'garage', 'maintenance'];
  static const _mobility = ['garage', 'vehicle', 'maintenance'];
  static const _sleep = ['bedroom', 'guest_bedroom'];
  static const _clothing = ['dresser', 'bedroom', 'guest_bedroom'];
  static const _leisure = ['living'];
  static const _logistics = [
    'warehouse',
    'shelving',
    'shipping',
    'stockroom',
    'storage',
  ];
  static const _paper = [
    'supplies',
    'office',
    'desk',
    'secretariat',
    'administration',
    'stockroom',
    'storage',
  ];

  /// Concept key (catalogue icon key) → place ids, most likely first.
  static const Map<String, List<String>> byConcept = {
    'computer': _office,
    'laptop': _office,
    'desktop': _office,
    'monitor': _office,
    'keyboard': _office,
    'mouse': _office,
    'mouse_pad': _office,
    'webcam': _office,
    'print': _paper,
    'scanner': _office,
    'fax': _office,
    'calculator': _office,
    'stapler': _office,
    'pen': _office,
    'edit': _office,
    'mail': _office,
    'envelope': _office,
    'archive': _office,
    'filing_cabinet': _office,
    'notebook_paper': _office,
    'desk_lamp': _office,
    'external_ssd': _office,
    'hard_drive': _office,
    'local_cafe': _provisions,
    'coffee': _provisions,
    'tea': _provisions,
    'rice_bowl': _provisions,
    'pasta': _provisions,
    'sugar': _provisions,
    'oil': _provisions,
    'bakery': _provisions,
    'flour': _provisions,
    'spice': _provisions,
    'canned_food': _provisions,
    'cereal': _provisions,
    'oatmeal': _provisions,
    'granola': _provisions,
    'honey': _provisions,
    'jam': _provisions,
    'chocolate': _provisions,
    'snack': _provisions,
    'sauce': _provisions,
    'pasta_sauce': _provisions,
    'vinegar': _provisions,
    'soy_sauce': _provisions,
    'ketchup': _provisions,
    'mustard': _provisions,
    'mayonnaise': _provisions,
    'nuts': _provisions,
    'beans_dry': _provisions,
    'broth': _provisions,
    'grocery': _provisions,
    'coffee_maker': _fresh,
    'espresso_machine': _fresh,
    'kettle': _fresh,
    'toaster': _fresh,
    'microwave': _fresh,
    'oven': _fresh,
    'blender': _fresh,
    'food_processor': _fresh,
    'rice_cooker': _fresh,
    'air_fryer': _fresh,
    'dishwasher': _fresh,
    'fridge': _fresh,
    'freezer': _fresh,
    'flatware': _fresh,
    'skillet': _fresh,
    'wok': _fresh,
    'chef_knife': _fresh,
    'cutting_board': _fresh,
    'dairy': _fresh,
    'meat': _fresh,
    'seafood': _fresh,
    'fruit': _fresh,
    'vegetable': _fresh,
    'frozen_food': _fresh,
    'egg': _fresh,
    'juice_bottle': _fresh,
    'lu_leafy_green': _fresh,
    'eggs_carton': _fresh,
    'yogurt_cup': _fresh,
    'cheese_block': _fresh,
    'butter_block': _fresh,
    'soap': _hygiene,
    'body_wash': _hygiene,
    'shampoo_bottle': _hygiene,
    'conditioner': _hygiene,
    'hand_soap': _hygiene,
    'toothbrush': _hygiene,
    'lotion': _hygiene,
    'sunscreen': _hygiene,
    'deodorant_stick': _hygiene,
    'shaving_cream': _hygiene,
    'hair_dryer': _hygiene,
    'hairbrush': _hygiene,
    'comb': _hygiene,
    'towel_bath': _hygiene,
    'cotton_swabs': _hygiene,
    'cotton_pads': _hygiene,
    'makeup_kit': _hygiene,
    'perfume': _hygiene,
    'first_aid': _hygiene,
    'medication': _hygiene,
    'tissue_box': _hygiene,
    'laundry_detergent': _upkeep,
    'fabric_softener': _upkeep,
    'bleach': _upkeep,
    'cleaning': _upkeep,
    'wash': _upkeep,
    'iron': _upkeep,
    'iron_board': _upkeep,
    'laundry_basket': _upkeep,
    'sponge': _upkeep,
    'trash_bags': _upkeep,
    'vacuum': _upkeep,
    'broom': _upkeep,
    'drill': _tools,
    'build': _tools,
    'construction': _tools,
    'hardware': _tools,
    'handyman': _tools,
    'toolbox': _tools,
    'pliers': _tools,
    'tape_measure': _tools,
    'level_tool': _tools,
    'carpentry': _tools,
    'plumbing': _tools,
    'electrical': _tools,
    'paint': _tools,
    'home_repair': _tools,
    'tire': _mobility,
    'oil_barrel': _mobility,
    'car_repair': _mobility,
    'pedal_bike': _mobility,
    'bicycle': _mobility,
    'two_wheeler': _mobility,
    'electric_scooter': _mobility,
    'helmet': _mobility,
    'bed': _sleep,
    'pillow': _sleep,
    'blanket': _sleep,
    'duvet_cover': _sleep,
    'sheet_set': _sleep,
    'mattress': _sleep,
    'nightstand': _sleep,
    'wardrobe': _clothing,
    'apparel': _clothing,
    'checkroom': _clothing,
    'jewelry_box': _clothing,
    'alarm_clock': _sleep,
    'tv': _leisure,
    'weekend': _leisure,
    'speaker': _leisure,
    'gamepad': _leisure,
    'bookshelf': _leisure,
    'coffee_table': _leisure,
    'floor_lamp': _leisure,
    'rug': _leisure,
    'piano': _leisure,
    'guitar': _leisure,
    'box': _logistics,
    'crate': _logistics,
    'local_shipping': _logistics,
  };

  /// Concept keys a location name elects that designate a place kind
  /// (« Cellier » → pantry, « Cave » → none).
  static const Map<String, String> placeByLocationConcept = {
    'kitchen': 'kitchen',
    'fridge': 'fridge',
    'freezer': 'fridge',
    'pantry': 'pantry',
    'pantry_room': 'pantry',
    'bedroom': 'bedroom',
    'bedroom_child': 'bedroom',
    'guest_room': 'guest_bedroom',
    'living': 'living',
    'bathroom': 'bathroom',
    'shower': 'bathroom',
    'laundry_room': 'laundry',
    'business': 'office',
    'office_room': 'office',
    'desk': 'desk',
    'dresser': 'dresser',
    'garage': 'garage',
    'workshop': 'workshop',
    'workshop_room': 'workshop',
    'directions_car': 'vehicle',
    'warehouse': 'warehouse',
    'factory': 'production',
  };

  /// Place kinds where an object named [name] usually lives, most likely
  /// first.
  static List<String> placesFor(String name, NodeType type) {
    if (type == NodeType.location) return const [];
    final concept = InventoryIconResolver.resolveKey(name: name, type: type);
    if (concept == null) return const [];
    return byConcept[concept] ?? const [];
  }

  /// The place kind a real node stands for: by name first (exact,
  /// aliases), then by the concept its name elects.
  static String? placeOfLocation(
    String locationName, {
    NodeType type = NodeType.location,
  }) {
    final named = EnvironmentCatalog.designatedBy(locationName, type: type);
    if (named != null) return named.kind;
    final concept = InventoryIconResolver.resolveKey(
      name: locationName,
      type: type,
    );
    return concept == null ? null : placeByLocationConcept[concept];
  }

  /// Kind of the real node [node]: [placeOfNode] (node id → catalogue place
  /// id) gives the identity of base or linked nodes (ENV-03), which
  /// outranks their possibly renamed name.
  static String? _kindOf(InventoryNode node, Map<String, String> placeOfNode) {
    final placeId = placeOfNode[node.id];
    if (placeId != null) return EnvironmentCatalog.byId(placeId)?.kind;
    return placeOfLocation(node.name, type: node.type);
  }

  /// Real nodes among [real] fitting an object named [name], grouped by
  /// kind, most likely kind first. Within a kind, nodes whose hierarchical
  /// context also fits (a fridge in a kitchen rather than in a garage) come
  /// first, the others after.
  static List<List<InventoryNode>> _rankedByPlace({
    required String name,
    required NodeType type,
    required List<InventoryNode> real,
    required Map<String, String> placeOfNode,
  }) {
    final kinds = placesFor(name, type);
    if (kinds.isEmpty) return const [];
    final byId = {for (final node in real) node.id: node};
    bool fitsByContext(InventoryNode node) {
      final seen = <String>{};
      var parent = byId[node.parentId];
      while (parent != null && seen.add(parent.id)) {
        if (kinds.contains(_kindOf(parent, placeOfNode))) return true;
        parent = byId[parent.parentId];
      }
      return false;
    }

    final realByKind = <String, List<InventoryNode>>{};
    for (final node in real) {
      final kind = _kindOf(node, placeOfNode);
      if (kind == null) continue;
      realByKind.putIfAbsent(kind, () => []).add(node);
    }
    final ranked = <List<InventoryNode>>[];
    for (final kind in kinds) {
      final nodes = realByKind[kind];
      if (nodes == null) continue;
      final inContext = nodes.where(fitsByContext).toList();
      if (inContext.isNotEmpty && inContext.length < nodes.length) {
        ranked
          ..add(inContext)
          ..add([
            for (final node in nodes)
              if (!inContext.contains(node)) node,
          ]);
      } else {
        ranked.add(nodes);
      }
    }
    return ranked;
  }

  /// Up to [limit] fitting real nodes, best first.
  static List<InventoryNode> suggest({
    required String name,
    required NodeType type,
    required List<InventoryNode> real,
    Map<String, String> placeOfNode = const {},
    int limit = 3,
  }) => _rankedByPlace(
    name: name,
    type: type,
    real: real,
    placeOfNode: placeOfNode,
  ).expand((nodes) => nodes).take(limit).toList(growable: false);

  /// The node to preselect, or null: only when the best group holds
  /// exactly one candidate (homonyms are never chosen between, an unknown
  /// name keeps the normal selector).
  static InventoryNode? preselect({
    required String name,
    required NodeType type,
    required List<InventoryNode> real,
    Map<String, String> placeOfNode = const {},
  }) {
    final ranked = _rankedByPlace(
      name: name,
      type: type,
      real: real,
      placeOfNode: placeOfNode,
    );
    if (ranked.isEmpty || ranked.first.length != 1) return null;
    return ranked.first.single;
  }
}
