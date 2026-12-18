import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Keeps a tree row at the same list-local Y across layout changes (V3-06-J /
/// V4-11-C2).
///
/// Used for expand/collapse, secondary info, path compact/decompact, and
/// action reveal so the manipulated element does not jump under the finger.
class TreeRowYAnchor {
  TreeRowYAnchor({
    required this.scrollController,
    required this.listKey,
    required this.rowKeys,
  });

  final ScrollController scrollController;
  final GlobalKey listKey;
  final Map<String, GlobalKey> rowKeys;

  /// Resolves a row key, including condensed path rows (`path-…`) that embed
  /// [id] when the node has no dedicated branch key yet.
  GlobalKey? keyFor(String id) {
    final direct = rowKeys[id];
    // A node condensed into a path keeps its unmounted branch key.
    if (direct?.currentContext != null) return direct;
    for (final entry in rowKeys.entries) {
      if (entry.key.startsWith('path-') && entry.key.contains(id)) {
        return entry.value;
      }
    }
    return null;
  }

  double? rowYInList(String id) {
    final listBox = listKey.currentContext?.findRenderObject() as RenderBox?;
    final rowKey = keyFor(id);
    final rowBox = rowKey?.currentContext?.findRenderObject() as RenderBox?;
    if (listBox == null || rowBox == null || !rowBox.hasSize) return null;
    return rowBox.localToGlobal(Offset.zero, ancestor: listBox).dy;
  }

  void correctRowY(String id, double yBefore) {
    if (!scrollController.hasClients) return;
    final yAfter = rowYInList(id);
    if (yAfter == null) return;
    final delta = yAfter - yBefore;
    if (delta.abs() < 0.5) return;
    final pos = scrollController.position;
    final target = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    if ((target - pos.pixels).abs() < 0.5) return;
    pos.jumpTo(target);
  }

  /// Runs [action] then corrects scroll (twice across frames) so [id] keeps Y.
  Future<void> runKeeping(
    String id,
    Future<void> Function() action,
  ) async {
    final yBefore = rowYInList(id);
    await action();
    if (yBefore == null) return;
    await SchedulerBinding.instance.endOfFrame;
    correctRowY(id, yBefore);
    await SchedulerBinding.instance.endOfFrame;
    correctRowY(id, yBefore);
  }
}
