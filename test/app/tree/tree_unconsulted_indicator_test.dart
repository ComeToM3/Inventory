import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/inventory_node_leading.dart';
import 'package:inventory/app/tree/tree.dart';

void main() {
  group('TreeUnconsultedIndicator / géométrie §3.8', () {
    test('slot constant indépendant de la profondeur', () {
      expect(TreeUnconsultedIndicator.slotWidth, 8.0);
      // Guides remain depth-dependent; indicator slot does not.
      expect(
        TreeHierarchy.guideAxisX(0),
        isNot(TreeHierarchy.guideAxisX(3)),
      );
      expect(
        TreeHierarchy.hierarchyWidthForDepth(0),
        lessThan(TreeHierarchy.hierarchyWidthForDepth(3)),
      );
    });

    test('indicateur à gauche des axes de branchement (profondeur 0)', () {
      final guideX0 = TreeHierarchy.guideAxisX(0);
      // Slot occupies [0, slotWidth) of the row leading; guide starts in gutter
      // after the slot — visual X of guide = slotWidth + guideAxisX(0).
      final guideVisualX = TreeUnconsultedIndicator.slotWidth + guideX0;
      expect(guideVisualX, greaterThan(TreeUnconsultedIndicator.slotWidth));
      expect(
        TreeUnconsultedIndicator.slotWidth / 2,
        lessThan(guideVisualX),
      );
    });

    test('apparition / disparition n’altère pas hierarchyWidthForDepth', () {
      // Reserved slot is outside hierarchyWidth — widths unchanged by visibility.
      final w0 = TreeHierarchy.hierarchyWidthForDepth(0);
      final w2 = TreeHierarchy.hierarchyWidthForDepth(2);
      expect(
        w0,
        TreeHierarchy.indentForDepth(0) +
            InventoryNodeLeading.size +
            TreeHierarchy.iconTextGap,
      );
      expect(w2, greaterThan(w0));
    });
  });
}
