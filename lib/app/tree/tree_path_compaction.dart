import 'package:flutter/foundation.dart';

/// Path compaction shared by the four tree spaces (ARB-05, ARB-16).
///
/// Works on the flattened visible rows only: it never changes the stored
/// hierarchy, the expansion state or business relations. Each space supplies
/// its own eligibility (structure, business visibility, transient states).
abstract final class TreePathCompaction {
  /// Shortest chain shown as `A › B`; a single node stays an ordinary row.
  static const minChainLength = 2;

  /// Whether the expanded row at [index] already shows its own content and
  /// must keep its own line (ARB-16.2): its first direct child is not a
  /// pass-through node, or it has several direct children.
  static bool mustStandAlone({
    required int index,
    required int rowCount,
    required int Function(int index) depthOf,
    required bool Function(int index) isExpanded,
    required bool Function(int index) isPassThrough,
  }) {
    if (!isExpanded(index)) return false;
    final depth = depthOf(index);
    final first = index + 1;
    if (first >= rowCount || depthOf(first) != depth + 1) return false;
    if (!isPassThrough(first)) return true;
    for (var j = first + 1; j < rowCount; j++) {
      final sibling = depthOf(j);
      if (sibling <= depth) break;
      if (sibling == depth + 1) return true;
    }
    return false;
  }

  /// Groups consecutive parent → child rows accepted by [canJoin]. Every row
  /// belongs to exactly one run, in order; runs shorter than [minChainLength]
  /// hold a single row.
  ///
  /// A root (depth 0) always keeps its own line, with its title, counter and
  /// commands: it is the permanent entry point of its space (OUV-10).
  static List<TreePathRun> condense({
    required int rowCount,
    required int Function(int index) depthOf,
    required bool Function(int index) canJoin,
  }) {
    bool joins(int index) => depthOf(index) > 0 && canJoin(index);
    final runs = <TreePathRun>[];
    var i = 0;
    while (i < rowCount) {
      if (joins(i)) {
        final depth0 = depthOf(i);
        var j = i + 1;
        while (j < rowCount &&
            depthOf(j) == depth0 + (j - i) &&
            joins(j)) {
          j++;
        }
        if (j - i >= minChainLength) {
          runs.add(TreePathRun(i, j));
          i = j;
          continue;
        }
      }
      runs.add(TreePathRun(i, i + 1));
      i++;
    }
    return runs;
  }
}

/// Visible rows `[start, end)` rendered as one line.
@immutable
class TreePathRun {
  const TreePathRun(this.start, this.end);

  final int start;
  final int end;

  int get length => end - start;

  bool get isPath => length >= TreePathCompaction.minChainLength;
}
