import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/inventory_node_leading.dart';
import 'package:inventory/app/tree/tree_hierarchy.dart';

void main() {
  test('rangée principale plus généreuse ; sous-ligne inchangée', () {
    expect(TreeHierarchy.minRowHeight, 48);
    expect(TreeHierarchy.minRowHeight / 40, closeTo(1.20, 0.001));
    expect(TreeHierarchy.secondaryRowHeight, 34);
    expect(TreeHierarchy.titleFontSize, 16);
    expect(TreeHierarchy.contentVerticalPadding, 7);
    expect(TreeHierarchy.locationVerticalPadding(expanded: false), 2);
    expect(TreeHierarchy.locationVerticalPadding(expanded: true), 0);
    expect(TreeHierarchy.indentPerLevel, 16);
    expect(InventoryNodeLeading.size, 21);
    expect(TreeHierarchy.priceColumnWidth, 64);
    expect(TreeHierarchy.reminderColumnWidth, 52);
    expect(TreeHierarchy.actionColumnWidth, 48);
    expect(TreeHierarchy.characteristicFontSize, 14);
    expect(TreeHierarchy.heartGlyphSize, 24);
  });
}
