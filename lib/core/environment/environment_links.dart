import 'dart:convert';

import '../domain/inventory_models.dart';

/// Which real location stands for each catalogue place, per space (ENV-03).
///
/// Written by the engine in the materialization transaction and kept in
/// `app_preferences` (an assistance referential, not business data), so a
/// materialized place stays recognized after being renamed or moved, while
/// homonyms elsewhere keep their own identity.
final class EnvironmentLinks {
  const EnvironmentLinks(this._bySpace);

  static const empty = EnvironmentLinks({});

  static const key = 'environment.links';

  final Map<InventorySpace, Map<String, String>> _bySpace;

  String? nodeFor(InventorySpace space, String placeId) =>
      _bySpace[space]?[placeId];

  Map<String, String> of(InventorySpace space) => _bySpace[space] ?? const {};

  /// No identity recorded: no base structure was ever constituted.
  bool get isEmpty => _bySpace.values.every((links) => links.isEmpty);

  /// Catalogue place [nodeId] stands for in [space], if any.
  String? placeOf(InventorySpace space, String nodeId) {
    for (final MapEntry(:key, :value) in of(space).entries) {
      if (value == nodeId) return key;
    }
    return null;
  }

  EnvironmentLinks linking(
    InventorySpace space,
    String placeId,
    String nodeId,
  ) => EnvironmentLinks({
    ..._bySpace,
    space: {...of(space), placeId: nodeId},
  });

  /// The node linked to [fromPlaceId] now stands for [toPlaceId] instead.
  EnvironmentLinks transferring(
    InventorySpace space,
    String fromPlaceId,
    String toPlaceId,
  ) {
    final nodeId = nodeFor(space, fromPlaceId);
    if (nodeId == null) return this;
    return EnvironmentLinks({
      ..._bySpace,
      space: {
        for (final MapEntry(:key, :value) in of(space).entries)
          if (key != fromPlaceId) key: value,
        toPlaceId: nodeId,
      },
    });
  }

  /// [absorbed] and [keep] become one identity, [keep]: in every space, the
  /// node of [absorbed] stands for [keep]. Null when both stand for a node
  /// in a same space (two distinct elements there, never merged).
  EnvironmentLinks? merging(String keep, String absorbed) {
    if (keep == absorbed) return this;
    var result = this;
    for (final space in InventorySpace.environmentSpaces) {
      if (nodeFor(space, absorbed) == null) continue;
      if (nodeFor(space, keep) != null) return null;
      result = result.transferring(space, absorbed, keep);
    }
    return result;
  }

  /// Malformed or unknown entries are ignored, never fatal.
  static EnvironmentLinks parse(String? raw) {
    if (raw == null || raw.isEmpty) return empty;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return empty;
    }
    if (decoded is! Map) return empty;
    final result = <InventorySpace, Map<String, String>>{};
    for (final space in InventorySpace.environmentSpaces) {
      final entries = decoded[space.storageValue];
      if (entries is! Map) continue;
      result[space] = {
        for (final MapEntry(:key, :value) in entries.entries)
          if (key is String && value is String) key: value,
      };
    }
    return EnvironmentLinks(result);
  }

  String serialize() => jsonEncode({
    for (final MapEntry(:key, :value) in _bySpace.entries)
      if (value.isNotEmpty) key.storageValue: value,
  });
}
