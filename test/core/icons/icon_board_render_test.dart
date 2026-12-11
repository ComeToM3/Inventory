import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/icons/inventory_icon_overrides.dart';
import 'package:inventory/core/icons/inventory_icon_spec.dart';

/// Garantit la présence des assets de remplacement.
void main() {
  test('chaque remplacement pointe vers un SVG présent', () {
    final byOrigin = <InventoryIconOrigin, int>{};
    final paths = <String>{};
    for (final entry in InventoryIconOverrides.byKey.entries) {
      final spec = entry.value;
      expect(spec, isA<InventorySvgIconSpec>());
      final svg = spec as InventorySvgIconSpec;
      expect(
        File(svg.assetPath).existsSync(),
        isTrue,
        reason: '${entry.key} -> ${svg.assetPath}',
      );
      paths.add(svg.assetPath);
      byOrigin[spec.origin] = (byOrigin[spec.origin] ?? 0) + 1;
    }
    expect(InventoryIconOverrides.byKey.length, greaterThan(200));
    expect(paths.length, greaterThan(150));
    expect(byOrigin[InventoryIconOrigin.lucide] ?? 0, greaterThan(100));
    expect(byOrigin[InventoryIconOrigin.original] ?? 0, greaterThan(20));
  });

  test('planche HTML de validation présente', () {
    final planche = File(
      'docs/rapport-v4/_v4-09-c5/planche-complementaires.html',
    );
    expect(planche.existsSync(), isTrue);
    final body = planche.readAsStringSync();
    expect(body.contains('v4-09-c5'), isTrue);
    expect(body.contains('<svg'), isTrue);
  });
}
