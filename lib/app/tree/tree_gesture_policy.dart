import 'package:flutter/gestures.dart';

import '../../core/domain/inventory_models.dart';
import '../../core/domain/system_locations.dart';

/// Isolated gesture timings and swipe eligibility (V3-ARCH-03 / ARCH-02 Option C).
///
/// Parameters intended for drag must not wrap horizontal swipe recognizers
/// (regression demonstrated in V3-ARCH-04-C3).
abstract final class TreeGesturePolicy {
  static const mediumPress = Duration(milliseconds: 350);
  static const longPress = Duration(milliseconds: 850);
  static const tripleGap = Duration(milliseconds: 350);
  static const scrollArmDelay = Duration(milliseconds: 180);

  /// Extra tolerance so finger tremor does not cancel long-press vs ScrollView.
  /// Apply only around [LongPressDraggable], never around row swipe.
  static const dragTouchSlop = 56.0;

  static const swipeActionSlot = 44.0;

  static const expandHoverDelay = Duration(milliseconds: 650);
  static const autoScrollEdge = 56.0;
  static const autoScrollStep = 28.0;

  static double effectiveDragTouchSlop(double? platformSlop) =>
      dragTouchSlop > (platformSlop ?? kTouchSlop)
          ? dragTouchSlop
          : (platformSlop ?? kTouchSlop);

  static bool isMediumPress(Duration held) =>
      held >= mediumPress && held < longPress;

  static bool isLongPressHold(Duration held) => held >= longPress;

  static bool swipeEnabled(InventoryNode node) =>
      !SystemLocations.isProtectedId(node.id);

  static bool swipeHasWithdraw(InventoryNode node) =>
      node.space == InventorySpace.goods && node.type.isItem;

  static bool swipeHasPurchase(InventoryNode node) => node.isToBuyNeed;

  /// Direct node reminders: none (V4-05-C6). Rappels only on Actions.
  static bool reminderEligible(InventoryNode node) => false;

  /// LTR panel: Renommer, [Retirer], Supprimer, [Rappel].
  static int leadingSwipeCount(InventoryNode node) {
    if (!swipeEnabled(node)) return 0;
    var count = swipeHasWithdraw(node) ? 3 : 2;
    if (reminderEligible(node)) count += 1;
    return count;
  }

  /// RTL panel: objectives, « Créer une action » and « Analyse » (goods
  /// items) or acquisition toward Biens / Stock (needs).
  static int trailingSwipeCount(InventoryNode node) {
    if (!swipeEnabled(node)) return 0;
    if (swipeHasWithdraw(node)) return 5;
    if (swipeHasPurchase(node)) return 2;
    return 0;
  }

  static double leadingSwipeExtent(InventoryNode node) =>
      leadingSwipeCount(node) * swipeActionSlot;

  static double trailingSwipeExtent(InventoryNode node) =>
      trailingSwipeCount(node) * swipeActionSlot;

  /// Financial and sentimental valuations are editable inline (V4-05-C4).
  static bool valuationEditable(InventoryNode node) =>
      node.space == InventorySpace.goods && node.type.isItem;
}
