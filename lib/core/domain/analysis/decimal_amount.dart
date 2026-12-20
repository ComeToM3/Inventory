/// Exact signed decimal: [units] × 10^-[scale]. Used for acquisition
/// amounts and quantities, which keep the precision of their source; sums
/// and products never round.
class DecimalAmount implements Comparable<DecimalAmount> {
  DecimalAmount(this.units, this.scale) {
    if (scale < 0) throw ArgumentError.value(scale, 'scale');
  }

  factory DecimalAmount.fromInt(int units, int scale) =>
      DecimalAmount(BigInt.from(units), scale);

  /// Parses `-12.345` (dot separator only).
  factory DecimalAmount.parse(String text) {
    final match = RegExp(r'^(-)?(\d+)(?:\.(\d+))?$').firstMatch(text.trim());
    if (match == null) throw FormatException('Not a decimal', text);
    final fraction = match.group(3) ?? '';
    final digits = BigInt.parse('${match.group(2)}$fraction');
    return DecimalAmount(match.group(1) == null ? digits : -digits, fraction.length);
  }

  static DecimalAmount? tryParse(String text) {
    try {
      return DecimalAmount.parse(text);
    } on FormatException {
      return null;
    }
  }

  static final zero = DecimalAmount(BigInt.zero, 0);

  final BigInt units;
  final int scale;

  bool get isNegative => units.isNegative;

  DecimalAmount rescaled(int newScale) {
    if (newScale < scale) {
      throw ArgumentError.value(newScale, 'newScale', 'would lose precision');
    }
    return DecimalAmount(units * BigInt.from(10).pow(newScale - scale), newScale);
  }

  /// Smallest scale that represents the same value exactly.
  DecimalAmount normalized() {
    var u = units;
    var s = scale;
    final ten = BigInt.from(10);
    while (s > 0 && u % ten == BigInt.zero) {
      u = u ~/ ten;
      s--;
    }
    return DecimalAmount(u, s);
  }

  DecimalAmount operator +(DecimalAmount other) {
    final s = scale > other.scale ? scale : other.scale;
    return DecimalAmount(rescaled(s).units + other.rescaled(s).units, s);
  }

  DecimalAmount operator -(DecimalAmount other) => this + (-other);

  DecimalAmount operator -() => DecimalAmount(-units, scale);

  DecimalAmount operator *(DecimalAmount other) =>
      DecimalAmount(units * other.units, scale + other.scale);

  /// Integer units at [targetScale] when exact and within 64 bits; null
  /// otherwise (the caller refuses rather than rounds).
  int? toIntAtScale(int targetScale) {
    final n = normalized();
    if (n.scale > targetScale) return null;
    final value = n.rescaled(targetScale).units;
    if (!value.isValidInt) return null;
    return value.toInt();
  }

  @override
  int compareTo(DecimalAmount other) {
    final s = scale > other.scale ? scale : other.scale;
    return rescaled(s).units.compareTo(other.rescaled(s).units);
  }

  @override
  bool operator ==(Object other) =>
      other is DecimalAmount && compareTo(other) == 0;

  @override
  int get hashCode {
    final n = normalized();
    return Object.hash(n.units, n.scale);
  }

  @override
  String toString() {
    final negative = units.isNegative;
    final digits = units.abs().toString().padLeft(scale + 1, '0');
    final whole = digits.substring(0, digits.length - scale);
    final fraction = digits.substring(digits.length - scale);
    return '${negative ? '-' : ''}$whole${scale == 0 ? '' : '.$fraction'}';
  }
}
