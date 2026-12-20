import 'analysis_records.dart';

enum AnalysisViolationKind {
  /// I4: an active element hosted on a missing or inactive good.
  hostNotActiveGood,

  /// I5: parent across the Biens / Analyse boundary.
  crossSpaceParent,

  /// A line on a node that cannot carry acquisition lines.
  invalidLineSubject,

  /// An ended element still placed or hosted.
  endedElementPlaced,

  /// `duplicate_of_id` designating the acquisition itself.
  selfDuplicate,

  /// A to-review pair whose designated acquisition is itself excluded.
  duplicateChain,
}

class AnalysisViolation {
  const AnalysisViolation(this.kind, this.id);

  final AnalysisViolationKind kind;
  final String id;

  @override
  String toString() => '${kind.name}($id)';
}

/// Checks the Analyse invariants that SQL constraints alone do not carry
/// (V5-REF-07 §4). Empty when the data is coherent.
List<AnalysisViolation> checkAnalysisIntegrity(AnalysisSnapshot snapshot) {
  final violations = <AnalysisViolation>[];
  for (final node in snapshot.nodes.values) {
    if (node.space == AnalysisNodeSpace.analysis) {
      final host = node.hostNodeId;
      if (node.isActive && host != null) {
        final target = snapshot.nodes[host];
        if (target == null || !target.isGood || !target.isActive) {
          violations.add(
            AnalysisViolation(AnalysisViolationKind.hostNotActiveGood, node.id),
          );
        }
      }
      if (!node.isActive && (host != null || node.parentId != null)) {
        violations.add(
          AnalysisViolation(AnalysisViolationKind.endedElementPlaced, node.id),
        );
      }
    }
    final parent = node.parentId == null ? null : snapshot.nodes[node.parentId];
    if (parent != null &&
        (parent.space == AnalysisNodeSpace.analysis) !=
            (node.space == AnalysisNodeSpace.analysis)) {
      violations.add(
        AnalysisViolation(AnalysisViolationKind.crossSpaceParent, node.id),
      );
    }
  }
  for (final line in snapshot.lines) {
    final subject = line.subjectNodeId;
    if (subject == null) continue;
    final node = snapshot.nodes[subject];
    if (node == null || !node.isAcquisitionSubject) {
      violations.add(
        AnalysisViolation(AnalysisViolationKind.invalidLineSubject, line.id),
      );
    }
  }
  for (final acquisition in snapshot.acquisitions) {
    final target = acquisition.duplicateOfId;
    if (target == null) continue;
    if (target == acquisition.id) {
      violations.add(
        AnalysisViolation(AnalysisViolationKind.selfDuplicate, acquisition.id),
      );
      continue;
    }
    final other = snapshot.acquisitionsById[target];
    if (acquisition.reviewState == ReviewState.toReview &&
        other != null &&
        other.reviewState == ReviewState.toReview &&
        other.duplicateOfId != null) {
      violations.add(
        AnalysisViolation(AnalysisViolationKind.duplicateChain, acquisition.id),
      );
    }
  }
  return violations;
}
