import '../domain/inventory_models.dart';
import '../domain/title_linguistics.dart';

/// Activity families the user may declare at first use or in Paramètres.
///
/// Assistance referentials only: they select which base structures Biens,
/// Stock and À acheter are given (ENV-02). They never create modes,
/// editions, or separate data.
///
/// Only [proposed] families are offered and constituted. Travail autonome
/// and Organisation (V4-REF-19-C1) are retired: still read from stored
/// preferences and backups, never offered again, and what they
/// constituted stays as the user left it.
enum UsageContext {
  personal('personal'),
  professional('professional', proposed: false),
  business('business'),
  organization('organization', proposed: false);

  const UsageContext(this.storageValue, {this.proposed = true});

  final String storageValue;

  /// Offered by the selector and given a base structure.
  final bool proposed;

  static final offered = [
    for (final value in values)
      if (value.proposed) value,
  ];

  static UsageContext? tryParse(String raw) {
    for (final value in values) {
      if (value.storageValue == raw) return value;
    }
    return null;
  }
}

/// A familiar place known to the application: an element of the base
/// structure models (ENV-02) and the semantic referential of destination
/// assistance (ENV-04).
///
/// It is never a node by itself. Constituting a base structure creates
/// ordinary nodes of its [type], linked to their place by identity (ENV-03).
/// One place has one identity in every space: the Biens « Chambre
/// principale » and the Stock « Chambre » are the same room.
final class CataloguePlace {
  const CataloguePlace({
    required this.id,
    required this.name,
    this.goodsName,
    this.aliases = const [],
    this.type = NodeType.location,
    this.parent,
    this.sharedKind,
    this.stockBaseFor = const {},
    this.goodsBaseFor = const {},
    this.takesOver,
    this.orientation = false,
  });

  /// Stable identifier (links). Never persisted on a node.
  final String id;

  /// Name given to the node the base structure creates.
  final String name;

  /// Name in Biens and À acheter when it differs from [name] (a second
  /// bedroom sits next to the main one there).
  final String? goodsName;

  /// Name of the node constituted in [space].
  String nameIn(InventorySpace space) => space == InventorySpace.stock
      ? name
      : goodsName ?? name;

  /// Other names designating the same place (« Frigo », « Salle d'eau »).
  final List<String> aliases;

  /// Business nature of the node: a location (a room, an area), a goods
  /// container (a fridge, a dresser: a good that holds things) or a simple
  /// item (an example of what the container holds).
  final NodeType type;

  /// Catalogue place this one sits in within the base structure; null
  /// directly under the space's permanent root.
  final String? parent;

  /// Purpose shared with places of other structures (an office cabinet, a
  /// secretariat cabinet: supplies); null when the place is its own kind.
  final String? sharedKind;

  /// What the place is for destination assistance (ENV-04).
  String get kind => sharedKind ?? id;

  /// Families whose base Stock structure includes this place.
  final Set<UsageContext> stockBaseFor;

  /// Families whose base Biens structure includes this place.
  final Set<UsageContext> goodsBaseFor;

  /// Whether the base structure of [space] for [contexts] includes this
  /// place; retired families give nothing. À acheter gathers the
  /// **structures** of Biens and Stock (locations and containers), each
  /// once, never the simple items of those spaces.
  bool isBaseOf(InventorySpace space, Set<UsageContext> contexts) {
    bool among(Set<UsageContext> families) =>
        families.any((family) => family.proposed && contexts.contains(family));
    return switch (space) {
      InventorySpace.stock => among(stockBaseFor),
      InventorySpace.goods => among(goodsBaseFor),
      InventorySpace.toBuy =>
        type != NodeType.item &&
            (among(stockBaseFor) || among(goodsBaseFor)),
      InventorySpace.analysis => false,
    };
  }

  /// Place of the flat V4-REF-19 structure this one replaces when that
  /// place is no longer part of the validated base (the domestic « Bureau »,
  /// a room in V4-REF-19, is the bedroom desk since V4-REF-19-C1).
  final String? takesOver;

  /// Parent location of an orientation's base structure, directly under the
  /// space's permanent root (« Maison ou appartement », « Entreprise »): an
  /// ordinary location holding the other places of that orientation.
  final bool orientation;

  Set<String> get matchKeys => {
    EnvironmentCatalog.placeKey(name),
    if (goodsName != null) EnvironmentCatalog.placeKey(goodsName!),
    for (final alias in aliases) EnvironmentCatalog.placeKey(alias),
  };

  /// Whether a real node named [locationName] designates this place.
  bool designates(String locationName) =>
      matchKeys.contains(EnvironmentCatalog.placeKey(locationName));

  @override
  bool operator ==(Object other) => other is CataloguePlace && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CataloguePlace($id)';
}

/// Result of constituting the base structures, by place name and space.
final class EnvironmentStructureOutcome {
  const EnvironmentStructureOutcome({
    this.created = const {},
    this.adopted = const [],
    this.ambiguous = const [],
    this.reorganized = const [],
  });

  /// New nodes of the base structures, per space.
  final Map<InventorySpace, List<String>> created;

  /// Existing nodes recognized as a place, now linked.
  final List<String> adopted;

  /// Places skipped because their name is borne by several candidates, or
  /// by a node of another nature (a name alone never proves a place).
  /// Listed once even when skipped in several spaces.
  final List<String> ambiguous;

  /// Untouched flat V4-REF-19 nodes placed in the hierarchy, with their
  /// nature.
  final List<String> reorganized;

  List<String> createdIn(InventorySpace space) => created[space] ?? const [];

  int get createdCount =>
      created.values.fold(0, (sum, names) => sum + names.length);

  bool get changed =>
      createdCount > 0 || adopted.isNotEmpty || reorganized.isNotEmpty;
}

/// Base structure models (ENV-02): constant definitions, independent of the
/// data any inventory holds.
abstract final class EnvironmentCatalog {
  static const _home = {UsageContext.personal};
  static const _freelance = {UsageContext.professional};
  static const _business = {UsageContext.business};
  static const _organization = {UsageContext.organization};

  /// Catalogue order is the creation order of a base structure; a place
  /// always follows its [CataloguePlace.parent], whose offered families
  /// include its own in each space. Names of goods (containers and simple
  /// items) constituted in Biens are unique there (LIN-02). Stock may hold
  /// homonymous containers of distinct branches (« Armoire »).
  ///
  /// Biens and Stock of a blank profile receive distinct pedagogical trees
  /// of three locations, five containers and five simple items. Structures
  /// of one space reach the other only when they are used (ENV-03). Simple
  /// items are never propagated.
  ///
  /// Each offered orientation has its own branch: its [CataloguePlace.orientation]
  /// place under the permanent root, its places inside.
  ///
  /// Places of earlier referentials stay in the catalogue for identity and
  /// recognition of inventories already constituted; they are no longer
  /// given to a blank profile.
  static const all = <CataloguePlace>[
    // Maison ou appartement.
    CataloguePlace(
      id: 'home',
      name: 'Maison ou appartement',
      aliases: ['Maison', 'Appartement', 'Logement', 'Domicile'],
      orientation: true,
      stockBaseFor: _home,
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'kitchen',
      name: 'Cuisine',
      aliases: ['Coin cuisine', 'Cuisinette'],
      parent: 'home',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'fridge',
      name: 'Réfrigérateur',
      aliases: ['Frigo', 'Frigidaire', 'Réfrigérateur-congélateur'],
      type: NodeType.itemContainer,
      parent: 'kitchen',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'milk',
      name: 'Lait',
      type: NodeType.item,
      parent: 'fridge',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'pantry',
      name: 'Garde-manger',
      aliases: ['Cellier', 'Arrière-cuisine'],
      type: NodeType.itemContainer,
      parent: 'kitchen',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'rice',
      name: 'Riz',
      type: NodeType.item,
      parent: 'pantry',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'freezer',
      name: 'Congélateur',
      type: NodeType.itemContainer,
      parent: 'kitchen',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'frozen_vegetables',
      name: 'Légumes surgelés',
      type: NodeType.item,
      parent: 'freezer',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'bedroom',
      name: 'Chambre',
      goodsName: 'Chambre principale',
      aliases: ['Chambre à coucher', 'Chambre des parents'],
      parent: 'home',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'desk',
      name: 'Bureau',
      type: NodeType.itemContainer,
      parent: 'bedroom',
      goodsBaseFor: _home,
      takesOver: 'office',
    ),
    CataloguePlace(
      id: 'home_computer',
      name: 'Ordinateur',
      type: NodeType.item,
      parent: 'desk',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'living',
      name: 'Salon',
      aliases: ['Séjour', 'Salle de séjour'],
      parent: 'home',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'guitar_case',
      name: 'Étui à guitare',
      type: NodeType.itemContainer,
      parent: 'living',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'guitar',
      name: 'Guitare',
      type: NodeType.item,
      parent: 'guitar_case',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'bookshelf',
      name: 'Bibliothèque',
      type: NodeType.itemContainer,
      parent: 'living',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'book',
      name: 'Livre',
      type: NodeType.item,
      parent: 'bookshelf',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'garage',
      name: 'Garage',
      parent: 'home',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'weight_stand',
      name: 'Support de musculation',
      type: NodeType.itemContainer,
      parent: 'garage',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'dumbbells',
      name: 'Haltères',
      type: NodeType.item,
      parent: 'weight_stand',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'home_toolbox',
      name: 'Coffre à outils',
      type: NodeType.itemContainer,
      parent: 'garage',
      sharedKind: 'tools',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'home_drill',
      name: 'Perceuse',
      type: NodeType.item,
      parent: 'home_toolbox',
      goodsBaseFor: _home,
    ),
    CataloguePlace(
      id: 'bathroom',
      name: 'Salle de bain',
      aliases: ['Salle de bains', "Salle d'eau"],
      parent: 'home',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'bath_cabinet',
      name: 'Armoire',
      type: NodeType.itemContainer,
      parent: 'bathroom',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'toothpaste',
      name: 'Dentifrice',
      type: NodeType.item,
      parent: 'bath_cabinet',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'laundry',
      name: 'Buanderie',
      parent: 'home',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'laundry_shelf',
      name: 'Étagère',
      type: NodeType.itemContainer,
      parent: 'laundry',
      stockBaseFor: _home,
    ),
    CataloguePlace(
      id: 'laundry_soap',
      name: 'Savon à lessive',
      type: NodeType.item,
      parent: 'laundry_shelf',
      stockBaseFor: _home,
    ),
    // Places of the earlier domestic referential: identity conserved.
    CataloguePlace(
      id: 'dresser',
      name: 'Commode',
      type: NodeType.itemContainer,
      parent: 'bedroom',
    ),
    CataloguePlace(
      id: 'guest_bedroom',
      name: 'Chambre secondaire',
      aliases: ["Chambre d'amis", 'Deuxième chambre', 'Chambre 2'],
      parent: 'home',
    ),
    // Travail autonome.
    CataloguePlace(
      id: 'office',
      name: 'Bureau',
      aliases: ['Bureau à domicile'],
      stockBaseFor: _freelance,
      goodsBaseFor: _freelance,
    ),
    CataloguePlace(
      id: 'office_cabinet',
      name: 'Armoire de bureau',
      type: NodeType.itemContainer,
      parent: 'office',
      sharedKind: 'supplies',
      stockBaseFor: _freelance,
    ),
    CataloguePlace(
      id: 'workshop',
      name: 'Atelier',
      stockBaseFor: _freelance,
      goodsBaseFor: _freelance,
    ),
    CataloguePlace(
      id: 'tool_cabinet',
      name: 'Armoire à outils',
      aliases: ['Servante'],
      type: NodeType.itemContainer,
      parent: 'workshop',
      sharedKind: 'tools',
      stockBaseFor: _freelance,
    ),
    CataloguePlace(
      id: 'vehicle',
      name: 'Véhicule',
      aliases: ['Voiture', 'Camionnette', 'Utilitaire'],
      type: NodeType.itemContainer,
      stockBaseFor: _freelance,
      goodsBaseFor: _freelance,
    ),
    CataloguePlace(id: 'stockroom', name: 'Réserve'),
    // Entreprise.
    CataloguePlace(
      id: 'company',
      name: 'Entreprise',
      aliases: ['Société', 'Locaux'],
      orientation: true,
      stockBaseFor: _business,
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'company_office',
      name: 'Bureau',
      parent: 'company',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'workstation',
      name: 'Poste de travail',
      type: NodeType.itemContainer,
      parent: 'company_office',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'business_computer',
      name: 'Ordinateur',
      type: NodeType.item,
      parent: 'workstation',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'filing_cabinet',
      name: 'Classeur',
      type: NodeType.itemContainer,
      parent: 'company_office',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'documents',
      name: 'Documents',
      type: NodeType.item,
      parent: 'filing_cabinet',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'company_workshop',
      name: 'Atelier',
      parent: 'company',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'business_toolbox',
      name: 'Coffre à outils',
      type: NodeType.itemContainer,
      parent: 'company_workshop',
      sharedKind: 'tools',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'business_drill',
      name: 'Perceuse',
      type: NodeType.item,
      parent: 'business_toolbox',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'workbench',
      name: 'Établi',
      type: NodeType.itemContainer,
      parent: 'company_workshop',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'vise',
      name: 'Étau',
      type: NodeType.item,
      parent: 'workbench',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'warehouse',
      name: 'Entrepôt',
      parent: 'company',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'handling_zone',
      name: 'Zone de manutention',
      type: NodeType.itemContainer,
      parent: 'warehouse',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'cart',
      name: 'Chariot',
      type: NodeType.item,
      parent: 'handling_zone',
      goodsBaseFor: _business,
    ),
    CataloguePlace(
      id: 'company_stockroom',
      name: 'Réserve',
      parent: 'company',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'reserve_shelf',
      name: 'Étagère',
      type: NodeType.itemContainer,
      parent: 'company_stockroom',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'raw_materials',
      name: 'Matières premières',
      type: NodeType.item,
      parent: 'reserve_shelf',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'storage_bin',
      name: 'Bac de rangement',
      type: NodeType.itemContainer,
      parent: 'company_stockroom',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'packaging',
      name: 'Emballages',
      type: NodeType.item,
      parent: 'storage_bin',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'admin_space',
      name: 'Espace administratif',
      parent: 'company',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'admin_cabinet',
      name: 'Armoire',
      type: NodeType.itemContainer,
      parent: 'admin_space',
      sharedKind: 'supplies',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'paper',
      name: 'Papier',
      type: NodeType.item,
      parent: 'admin_cabinet',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'drawer',
      name: 'Tiroir',
      type: NodeType.itemContainer,
      parent: 'admin_space',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'pens',
      name: 'Stylos',
      type: NodeType.item,
      parent: 'drawer',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'cleaning_space',
      name: "Espace d'entretien",
      parent: 'company',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'cleaning_cabinet',
      name: 'Armoire',
      type: NodeType.itemContainer,
      parent: 'cleaning_space',
      stockBaseFor: _business,
    ),
    CataloguePlace(
      id: 'disinfectant',
      name: 'Désinfectant',
      type: NodeType.item,
      parent: 'cleaning_cabinet',
      stockBaseFor: _business,
    ),
    // Places of the earlier business referential: identity conserved.
    CataloguePlace(
      id: 'reception',
      name: 'Accueil',
      aliases: ['Réception'],
      parent: 'company',
    ),
    CataloguePlace(
      id: 'administration',
      name: 'Administration',
      parent: 'company',
    ),
    CataloguePlace(
      id: 'supplies_cabinet',
      name: 'Armoire à fournitures',
      type: NodeType.itemContainer,
      parent: 'administration',
      sharedKind: 'supplies',
    ),
    CataloguePlace(
      id: 'shelving',
      name: 'Rayonnage',
      aliases: ['Étagères'],
      type: NodeType.itemContainer,
      parent: 'warehouse',
    ),
    CataloguePlace(
      id: 'shipping',
      name: 'Expédition',
      parent: 'company',
    ),
    CataloguePlace(
      id: 'breakroom',
      name: 'Salle de pause',
      aliases: ['Cafétéria', 'Salle de repos'],
      parent: 'company',
    ),
    // Organisation (association, école, collectivité).
    CataloguePlace(
      id: 'secretariat',
      name: 'Secrétariat',
      stockBaseFor: _organization,
      goodsBaseFor: _organization,
    ),
    CataloguePlace(
      id: 'secretariat_cabinet',
      name: 'Armoire de secrétariat',
      type: NodeType.itemContainer,
      parent: 'secretariat',
      sharedKind: 'supplies',
      stockBaseFor: _organization,
    ),
    CataloguePlace(
      id: 'meeting_room',
      name: 'Salle de réunion',
      parent: 'company',
      stockBaseFor: _organization,
      goodsBaseFor: {UsageContext.organization},
    ),
    CataloguePlace(
      id: 'storage',
      name: 'Local de rangement',
      aliases: ['Remise'],
      stockBaseFor: _organization,
      goodsBaseFor: _organization,
    ),
    CataloguePlace(
      id: 'storage_cabinet',
      name: 'Armoire de rangement',
      type: NodeType.itemContainer,
      parent: 'storage',
      sharedKind: 'storage',
      stockBaseFor: _organization,
    ),
    CataloguePlace(
      id: 'maintenance',
      name: "Local d'entretien",
      aliases: ['Maintenance', 'Local technique'],
      stockBaseFor: _organization,
      goodsBaseFor: _organization,
    ),
    // Semantic referential only: recognized among real locations.
    CataloguePlace(id: 'workspace', name: 'Espace de travail'),
    CataloguePlace(id: 'production', name: 'Production'),
  ];

  static CataloguePlace? byId(String id) {
    for (final place in all) {
      if (place.id == id) return place;
    }
    return null;
  }

  /// Base Stock structure for [contexts], parents first, no repeats.
  static List<CataloguePlace> stockBaseFor(Set<UsageContext> contexts) =>
      baseFor(InventorySpace.stock, contexts);

  /// Base structure of [space] for [contexts], parents first, no repeats.
  static List<CataloguePlace> baseFor(
    InventorySpace space,
    Set<UsageContext> contexts,
  ) => [
    for (final place in all)
      if (place.isBaseOf(space, contexts)) place,
  ];

  /// The catalogue place a node name designates, if any: of the node's
  /// [type] first (« Bureau » is a room as a location, a desk as a goods
  /// container), else the first in catalogue order.
  static CataloguePlace? designatedBy(String nodeName, {NodeType? type}) {
    final key = placeKey(nodeName);
    final named = [
      for (final place in all)
        if (place.matchKeys.contains(key)) place,
    ];
    return named.where((place) => place.type == type).firstOrNull ??
        named.firstOrNull;
  }

  /// Name comparison key shared by recognition and constitution: the
  /// interpretation normalization (case, accents, punctuation) with each
  /// word singularized (« Salle de bains » = « salle de bain »).
  static String placeKey(String raw) => TitleLinguistics.normalize(raw)
      .split(' ')
      .where((token) => token.isNotEmpty)
      .map(TitleLinguistics.singularize)
      .join(' ');
}
