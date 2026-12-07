import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/stock_quantity.dart';

void main() {
  test('five levels cycle 1 → 3/4 → 2/4 → 1/4 → 0 → 1', () {
    expect(StockLevel.full.next, StockLevel.threeQuarters);
    expect(StockLevel.threeQuarters.next, StockLevel.half);
    expect(StockLevel.half.next, StockLevel.quarter);
    expect(StockLevel.quarter.next, StockLevel.empty);
    expect(StockLevel.empty.next, StockLevel.full);
  });

  test('stored quarters map onto five states', () {
    expect(StockLevel.fromStoredQuarters(0), StockLevel.empty);
    expect(StockLevel.fromStoredQuarters(-2), StockLevel.empty);
    expect(StockLevel.fromStoredQuarters(1), StockLevel.quarter);
    expect(StockLevel.fromStoredQuarters(2), StockLevel.half);
    expect(StockLevel.fromStoredQuarters(3), StockLevel.threeQuarters);
    expect(StockLevel.fromStoredQuarters(4), StockLevel.full);
    expect(StockLevel.fromStoredQuarters(10), StockLevel.full);
  });

  test('labels are homogeneous quarter fractions', () {
    expect(StockLevel.full.label, '1');
    expect(StockLevel.threeQuarters.label, '3/4');
    expect(StockLevel.half.label, '2/4');
    expect(StockLevel.quarter.label, '1/4');
    expect(StockLevel.empty.label, '0');
  });

  test('proportions match the regular graduation', () {
    expect(StockLevel.full.proportion, 1.0);
    expect(StockLevel.threeQuarters.proportion, 0.75);
    expect(StockLevel.half.proportion, 0.50);
    expect(StockLevel.quarter.proportion, 0.25);
    expect(StockLevel.empty.proportion, 0.0);
  });

  test('parseLabel accepts current and legacy glyphs', () {
    expect(StockLevel.parseLabel('1'), StockLevel.full);
    expect(StockLevel.parseLabel('3/4'), StockLevel.threeQuarters);
    expect(StockLevel.parseLabel('2/4'), StockLevel.half);
    expect(StockLevel.parseLabel('1/4'), StockLevel.quarter);
    expect(StockLevel.parseLabel('0'), StockLevel.empty);
    expect(StockLevel.parseLabel('½'), StockLevel.half);
    expect(StockLevel.parseLabel('¼'), StockLevel.quarter);
  });
}
