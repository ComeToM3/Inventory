import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';

void main() {
  test('SentimentalValuation cycles 1→2→…→5→1', () {
    expect(const SentimentalValuation(1).cycled.rating, 2);
    expect(const SentimentalValuation(4).cycled.rating, 5);
    expect(const SentimentalValuation(5).cycled.rating, 1);
  });
}
