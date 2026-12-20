import '../inventory_models.dart';
import 'acquisition_aggregator.dart';
import 'analysis_projection.dart';
import 'analysis_records.dart';

/// Place of a node in the Analyse tree (V5-REF-06-C1 §3.1).
enum AnalysisRole {
  /// Permanent root of Analyse: carries the active total.
  root,

  /// Good with at least one acquisition or purchase proof.
  member,

  /// Good without acquisition carrying an Analyse element: not an acquisition.
  host,

  /// Biens location or container needed to place members and hosts.
  ancestor,

  /// Own Analyse grouping (« Logiciels », « Services »).
  grouping,

  /// Own Analyse element (software, service, subscription).
  element,
}

/// Everything the Analyse space shows, read in one transaction (V5-DEV-03).
/// Nothing is stored: every figure is computed from the current structure.
class AnalysisView {
  AnalysisView({
    required this.projection,
    required this.nodes,
    required this.names,
    required this.repriseJournal,
  });

  final AnalysisProjection projection;

  /// Visible active nodes and the Analyse root, as the other spaces see them
  /// (names, icons, types, sibling order).
  final Map<String, InventoryNode> nodes;

  /// Stored name of every node, withdrawn goods and ended elements included.
  final Map<String, String> names;

  /// Decoded reprise journal. It may list processed sources (purchases from
  /// À acheter) before any reprise has run.
  final Map<String, Object?>? repriseJournal;

  AnalysisSnapshot get snapshot => projection.snapshot;

  String get rootId => projection.analysisRootId;

  late final AcquisitionAggregator aggregator = AcquisitionAggregator(
    projection,
  );

  bool get repriseCompleted => repriseJournal?['first_run'] != null;

  /// Active members, hosts, ancestors and own Analyse nodes: nothing to show.
  bool get isEmpty =>
      projection.visibleGoodsIds.isEmpty &&
      projection.activeAnalysisNodeIds.isEmpty;

  AnalysisRole roleOf(String nodeId) {
    if (nodeId == rootId) return AnalysisRole.root;
    final node = snapshot.nodes[nodeId];
    if (node != null && node.space == AnalysisNodeSpace.analysis) {
      return node.isLocation ? AnalysisRole.grouping : AnalysisRole.element;
    }
    if (projection.isMember(nodeId)) return AnalysisRole.member;
    if (projection.hostGoodIds.contains(nodeId)) return AnalysisRole.host;
    return AnalysisRole.ancestor;
  }

  /// Children in display order: goods-side nodes in their Biens order, then
  /// own Analyse nodes in theirs. The two orders are never interleaved since
  /// sibling ranks of different spaces are not comparable.
  List<InventoryNode> childrenOf(String nodeId) =>
      _orderedChildren[nodeId] ?? const [];

  late final Map<String, List<InventoryNode>> _orderedChildren = () {
    final map = <String, List<InventoryNode>>{};
    for (final parentId in {rootId, ...nodes.keys}) {
      final kids = [
        for (final id in projection.childrenOf(parentId)) ?nodes[id],
      ];
      if (kids.isEmpty) continue;
      kids.sort(_compareSiblings);
      map[parentId] = kids;
    }
    return map;
  }();

  static int _compareSiblings(InventoryNode a, InventoryNode b) {
    final byGroup = _spaceRank(a).compareTo(_spaceRank(b));
    if (byGroup != 0) return byGroup;
    final byOrder = a.siblingOrder.compareTo(b.siblingOrder);
    if (byOrder != 0) return byOrder;
    return a.id.compareTo(b.id);
  }

  static int _spaceRank(InventoryNode node) =>
      node.space == InventorySpace.analysis ? 1 : 0;

  /// Acquisitions with at least one line on [nodeId], dated first in
  /// chronological order, undated last.
  List<AcquisitionRecord> acquisitionsOf(String nodeId) {
    final ids = <String>{
      for (final line in snapshot.lines)
        if (line.subjectNodeId == nodeId) line.acquisitionId,
    };
    return sortAcquisitions([
      for (final id in ids) ?snapshot.acquisitionsById[id],
    ]);
  }

  static List<AcquisitionRecord> sortAcquisitions(
    Iterable<AcquisitionRecord> acquisitions,
  ) => acquisitions.toList()
    ..sort((a, b) {
      final da = a.acquiredOn;
      final db = b.acquiredOn;
      if (da != db) {
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      }
      return a.id.compareTo(b.id);
    });

  /// Subjects of [acquisitionId]'s lines other than [nodeId]: the
  /// acquisition is shared when this is not empty.
  Set<String?> otherSubjectsOf(String acquisitionId, String nodeId) => {
    for (final line
        in snapshot.linesByAcquisition[acquisitionId] ?? const <AcquisitionLineRecord>[])
      if (line.subjectNodeId != nodeId) line.subjectNodeId,
  };

  /// Cost of [nodeId]'s lines within one acquisition.
  MoneyAmount contributionOf(String acquisitionId, String nodeId) {
    var sum = const MoneyAmount();
    var any = false;
    for (final line
        in snapshot.linesByAcquisition[acquisitionId] ?? const <AcquisitionLineRecord>[]) {
      if (line.subjectNodeId != nodeId) continue;
      any = true;
      sum = sum + aggregator.lineCost(line);
    }
    return any ? sum : const MoneyAmount.absent();
  }

  late final Map<String, DocumentRecord> _documentsById = {
    for (final document in snapshot.documents) document.id: document,
  };

  List<DocumentRecord> documentsOfNode(String nodeId) => [
    for (final link in snapshot.links)
      if (link.nodeId == nodeId) ?_documentsById[link.documentId],
  ];

  List<DocumentRecord> documentsOfAcquisition(String acquisitionId) => [
    for (final link in snapshot.links)
      if (link.acquisitionId == acquisitionId) ?_documentsById[link.documentId],
  ];

  /// Documents associated with nothing: « À traiter » (V5-REF-06-C1 §3.1).
  late final List<DocumentRecord> pendingDocuments = () {
    final linked = {for (final link in snapshot.links) link.documentId};
    return [
      for (final document in snapshot.documents)
        if (!linked.contains(document.id)) document,
    ];
  }();

  /// Acquisitions forming a possible-duplicate pair with [acquisitionId], in
  /// either direction.
  List<AcquisitionRecord> duplicatesOf(String acquisitionId) {
    final self = snapshot.acquisitionsById[acquisitionId];
    return [
      for (final other in snapshot.acquisitions)
        if (other.id != acquisitionId &&
            (other.duplicateOfId == acquisitionId ||
                self?.duplicateOfId == other.id))
          other,
    ];
  }

  /// Acquisitions with lines only on withdrawn goods or ended elements.
  List<AcquisitionBreakdown> get historicalBreakdowns => [
    for (final b in aggregator.countedBreakdowns)
      if (b.standing == AcquisitionStanding.historical) b,
  ];

  /// Acquisitions without any attributed line.
  List<AcquisitionBreakdown> get unassignedBreakdowns => [
    for (final b in aggregator.countedBreakdowns)
      if (b.standing == AcquisitionStanding.unassigned) b,
  ];

  /// Withdrawn good or ended element.
  bool isHistoricalSubject(String nodeId) {
    final node = snapshot.nodes[nodeId];
    return node != null && !node.isActive;
  }
}
