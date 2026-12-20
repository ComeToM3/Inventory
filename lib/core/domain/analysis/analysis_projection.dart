import 'analysis_records.dart';

/// What Analyse shows, computed from the shared structure (V5-REF-06-C1
/// §3.1, §3.4; V5-REF-07 §2.2). Nothing here is stored: a rename, move,
/// withdrawal or link change is reflected at the next computation.
class AnalysisProjection {
  AnalysisProjection(
    this.snapshot, {
    required this.goodsRootId,
    required this.analysisRootId,
  });

  final AnalysisSnapshot snapshot;
  final String goodsRootId;
  final String analysisRootId;

  /// Acquisitions that establish membership: every one except those still
  /// proposed by the interpretation engine.
  late final Set<String> establishingAcquisitionIds = {
    for (final acquisition in snapshot.acquisitions)
      if (acquisition.reviewState != ReviewState.proposed) acquisition.id,
  };

  /// Active goods (simple or container) with at least one line in an
  /// establishing acquisition, or linked to a purchase proof.
  late final Set<String> admissibleGoodIds = () {
    final ids = <String>{};
    for (final line in snapshot.lines) {
      final subject = line.subjectNodeId;
      if (subject == null) continue;
      if (!establishingAcquisitionIds.contains(line.acquisitionId)) continue;
      if (_isActiveGood(subject)) ids.add(subject);
    }
    final proofs = {
      for (final document in snapshot.documents)
        if (document.qualification == DocumentQualification.purchaseProof)
          document.id,
    };
    for (final link in snapshot.links) {
      final node = link.nodeId;
      if (node != null && proofs.contains(link.documentId) && _isActiveGood(node)) {
        ids.add(node);
      }
    }
    return ids;
  }();

  bool isMember(String goodId) => admissibleGoodIds.contains(goodId);

  /// Active Analyse elements and groupings (own structure).
  late final Set<String> activeAnalysisNodeIds = {
    for (final node in snapshot.nodes.values)
      if (node.space == AnalysisNodeSpace.analysis &&
          node.isActive &&
          node.id != analysisRootId)
        node.id,
  };

  /// Goods shown without being members: hosts of an active element (a good
  /// without acquisition carrying a service is an ancestor, not a member).
  late final Set<String> hostGoodIds = {
    for (final id in activeAnalysisNodeIds)
      if (snapshot.nodes[id]!.hostNodeId case final host?)
        if (_isActiveGood(host)) host,
  };

  /// Structural ancestors needed to place members and hosts at their common
  /// position: the Biens chain below the permanent root.
  late final Set<String> ancestorIds = () {
    final ids = <String>{};
    for (final start in {...admissibleGoodIds, ...hostGoodIds}) {
      var cursor = snapshot.nodes[start]?.parentId;
      final seen = <String>{};
      while (cursor != null && cursor != goodsRootId && seen.add(cursor)) {
        final node = snapshot.nodes[cursor];
        if (node == null || !node.isActive) break;
        if (!admissibleGoodIds.contains(cursor) &&
            !hostGoodIds.contains(cursor)) {
          ids.add(cursor);
        }
        cursor = node.parentId;
      }
    }
    return ids;
  }();

  /// Goods-side nodes present in Analyse: members, hosts and ancestors.
  late final Set<String> visibleGoodsIds = {
    ...admissibleGoodIds,
    ...hostGoodIds,
    ...ancestorIds,
  };

  bool isVisible(String nodeId) =>
      visibleGoodsIds.contains(nodeId) || activeAnalysisNodeIds.contains(nodeId);

  /// Parent in the Analyse tree: the Biens parent for goods-side nodes, the
  /// host for a hosted element, the own parent otherwise. Top-level nodes
  /// hang from the Analyse root.
  String? projectedParentOf(String nodeId) {
    if (nodeId == analysisRootId) return null;
    final node = snapshot.nodes[nodeId];
    if (node == null || !isVisible(nodeId)) return null;
    if (node.space == AnalysisNodeSpace.analysis) {
      return node.hostNodeId ?? node.parentId ?? analysisRootId;
    }
    final parent = node.parentId;
    if (parent == null || parent == goodsRootId) return analysisRootId;
    return visibleGoodsIds.contains(parent) ? parent : analysisRootId;
  }

  late final Map<String, List<String>> _children = () {
    final map = <String, List<String>>{};
    for (final id in [...visibleGoodsIds, ...activeAnalysisNodeIds]) {
      final parent = projectedParentOf(id);
      if (parent != null) (map[parent] ??= []).add(id);
    }
    return map;
  }();

  List<String> childrenOf(String nodeId) => _children[nodeId] ?? const [];

  /// Every visible descendant of [nodeId], [nodeId] excluded.
  Iterable<String> descendantsOf(String nodeId) sync* {
    final pending = [...childrenOf(nodeId)];
    final seen = <String>{};
    while (pending.isNotEmpty) {
      final id = pending.removeLast();
      if (!seen.add(id)) continue;
      yield id;
      pending.addAll(childrenOf(id));
    }
  }

  /// Goods that would leave Analyse between two states (the interface asks
  /// for confirmation before such a change, V5-REF-06-C1 §3.5, §3.6).
  static Set<String> goodsLeaving(
    AnalysisProjection before,
    AnalysisProjection after,
  ) => before.admissibleGoodIds.difference(after.admissibleGoodIds);

  /// Goods that would leave Analyse after a change still to be confirmed
  /// (V5-REF-06-C1 §3.5): links removed, documents requalified or deleted,
  /// acquisitions deleted. [newProofGoodIds] receive a new purchase proof.
  Set<String> goodsLeavingWith({
    Set<String> removedLinkIds = const {},
    Map<String, DocumentQualification> requalified = const {},
    Set<String> removedDocumentIds = const {},
    Set<String> removedAcquisitionIds = const {},
    Set<String> newProofGoodIds = const {},
  }) {
    final after = AnalysisProjection(
      AnalysisSnapshot(
        nodes: snapshot.nodes.values.toList(),
        acquisitions: [
          for (final a in snapshot.acquisitions)
            if (!removedAcquisitionIds.contains(a.id)) a,
        ],
        lines: [
          for (final l in snapshot.lines)
            if (!removedAcquisitionIds.contains(l.acquisitionId)) l,
        ],
        fieldStates: snapshot.fieldStates,
        documents: [
          for (final d in snapshot.documents)
            if (!removedDocumentIds.contains(d.id))
              switch (requalified[d.id]) {
                null => d,
                final q => DocumentRecord(
                  id: d.id,
                  relPath: d.relPath,
                  qualification: q,
                  contentSha256: d.contentSha256,
                  displayName: d.displayName,
                  mimeType: d.mimeType,
                  byteSize: d.byteSize,
                ),
              },
        ],
        links: [
          for (final l in snapshot.links)
            if (!removedLinkIds.contains(l.id) &&
                !removedDocumentIds.contains(l.documentId) &&
                !removedAcquisitionIds.contains(l.acquisitionId))
              l,
        ],
      ),
      goodsRootId: goodsRootId,
      analysisRootId: analysisRootId,
    );
    return goodsLeaving(this, after).difference(newProofGoodIds);
  }

  bool _isActiveGood(String id) {
    final node = snapshot.nodes[id];
    return node != null && node.isGood && node.isActive;
  }
}
