import '../../core/domain/analysis/acquisition_aggregator.dart';
import '../../core/domain/analysis/acquisition_reprise.dart';
import '../../core/domain/analysis/analysis_records.dart';
import '../../core/domain/analysis/decimal_amount.dart';
import '../app_strings.dart';

/// Presentation of Analyse amounts (V5-DEV-03). Absent is never 0, an
/// uncertain or incomplete amount always says so, and currencies are never
/// converted nor summed together.

String _group(String digits) => digits.replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
  (m) => '${m[1]} ',
);

String _currencySuffix(String currency) =>
    currency == 'CAD' ? '\$' : currency;

/// Exact amount with every significant decimal, at least two:
/// `1 234,50 $`, `12,345 USD`.
String formatAnalysisAmount(DecimalAmount value, String currency) {
  var amount = value.normalized();
  if (amount.scale < 2) amount = amount.rescaled(2);
  final text = amount.toString();
  final negative = text.startsWith('-');
  final unsigned = negative ? text.substring(1) : text;
  final dot = unsigned.indexOf('.');
  final whole = _group(unsigned.substring(0, dot));
  final fraction = unsigned.substring(dot + 1);
  return '${negative ? '-' : ''}$whole,$fraction ${_currencySuffix(currency)}';
}

/// Whole units, rounded half away from zero, for the tree's value column:
/// `1 235 $`, `12 USD`.
String formatAnalysisCompact(DecimalAmount value, String currency) {
  final n = value.normalized();
  var whole = n.units;
  if (n.scale > 0) {
    final divisor = BigInt.from(10).pow(n.scale);
    final half = divisor ~/ BigInt.two;
    final magnitude = n.units.abs();
    var rounded = magnitude ~/ divisor;
    if (magnitude % divisor >= half) rounded += BigInt.one;
    whole = n.units.isNegative ? -rounded : rounded;
  }
  final digits = _group(whole.abs().toString());
  return '${whole.isNegative ? '-' : ''}$digits ${_currencySuffix(currency)}';
}

/// State words of an amount: « incomplet », « à vérifier », « calculé ».
List<String> analysisStateWords(MoneyAmount amount) => [
  if (amount.incomplete) AppStrings.analysisStateIncomplete,
  if (amount.uncertain) AppStrings.analysisStateUncertain,
  if (amount.computed) AppStrings.analysisStateComputed,
];

/// `1 250,00 $ (incomplet, à vérifier)`; nothing known gives
/// `montant inconnu`.
String describeAnalysisAmount(MoneyAmount amount, String currency) {
  final value = amount.value;
  final words = analysisStateWords(amount);
  if (value == null) {
    return AppStrings.analysisUnknownAmount;
  }
  final text = formatAnalysisAmount(value, currency);
  return words.isEmpty ? text : '$text (${words.join(', ')})';
}

/// One description per currency, Canadian dollar first.
List<String> describeAnalysisTotals(CurrencyTotals totals) => [
  for (final currency in totals.currencies)
    describeAnalysisAmount(totals[currency]!, currency),
];

/// What the value column shows for a branch: the first currency with a known
/// amount (Canadian dollar first), rounded, followed by compact markers that
/// cover every currency: `+` incomplete, `?` to verify, `…` other currencies
/// exist. Nothing at all gives an empty label.
class AnalysisCompactValue {
  const AnalysisCompactValue({required this.text, required this.semantics});

  static const empty = AnalysisCompactValue(text: '', semantics: '');

  final String text;
  final String semantics;

  bool get isEmpty => text.isEmpty;

  factory AnalysisCompactValue.of(CurrencyTotals totals) {
    if (totals.isEmpty) return empty;
    final currencies = totals.currencies;
    final currency = currencies.firstWhere(
      (c) => totals[c]!.value != null,
      orElse: () => currencies.first,
    );
    final value = totals[currency]!.value;
    final base = value == null
        ? '—'
        : formatAnalysisCompact(value, currency);
    final incomplete = currencies.any((c) => totals[c]!.incomplete);
    final uncertain = currencies.any((c) => totals[c]!.uncertain);
    final others = currencies.length > 1;
    final markers = [
      if (incomplete) '+',
      if (uncertain) '?',
      if (others) '…',
    ].join();
    final words = [
      if (incomplete) AppStrings.analysisStateIncomplete,
      if (uncertain) AppStrings.analysisStateUncertain,
      if (others) AppStrings.analysisOtherCurrencies,
    ];
    final spoken = value == null
        ? AppStrings.analysisUnknownAmount
        : formatAnalysisAmount(value, currency);
    return AnalysisCompactValue(
      text: '$base$markers',
      semantics: words.isEmpty ? spoken : '$spoken, ${words.join(', ')}',
    );
  }
}

String analysisOriginLabel(AcquisitionOrigin origin) => switch (origin) {
  AcquisitionOrigin.manual => AppStrings.analysisOriginManual,
  AcquisitionOrigin.document => AppStrings.analysisOriginDocument,
  AcquisitionOrigin.toBuy => AppStrings.analysisOriginToBuy,
  AcquisitionOrigin.legacyFields => AppStrings.analysisOriginLegacy,
  AcquisitionOrigin.engine => AppStrings.analysisOriginEngine,
};

String analysisReviewLabel(ReviewState state) => switch (state) {
  ReviewState.confirmed => AppStrings.analysisReviewConfirmed,
  ReviewState.toReview => AppStrings.analysisReviewToReview,
  ReviewState.proposed => AppStrings.analysisReviewProposed,
};

String analysisFieldStateLabel(FieldStateKind state) => switch (state) {
  FieldStateKind.uncertain => AppStrings.analysisStateUncertain,
  FieldStateKind.userCorrected => AppStrings.analysisStateCorrected,
  FieldStateKind.proposed => AppStrings.analysisStateProposed,
};

/// Reason recorded with an information state, in words; null when none is
/// known.
String? analysisStateReason(FieldStateRecord? state) {
  final detail = state?.detail;
  if (detail == null) return null;
  return switch (detail['reason']) {
    repriseReasonPriceScope => AppStrings.analysisReasonPriceScope,
    repriseReasonInvalidDate => AppStrings.analysisReasonInvalidDate(
      '${detail['original'] ?? ''}',
    ),
    _ => null,
  };
}

const _moneyFields = {
  AcquisitionField.subtotalAmount,
  AcquisitionField.taxAmount,
  AcquisitionField.feesAmount,
  AcquisitionField.totalAmount,
  AcquisitionField.unitAmount,
  AcquisitionField.lineAmount,
  AcquisitionField.lineTax,
};

/// « Valeur d'origine : 12,50 $ (Anciens champs…). » for a corrected
/// information, whose first original value the engine keeps; null
/// otherwise. An original that was absent reads « Non renseigné ».
String? analysisCorrectionNote(FieldStateRecord? state, String currency) {
  final detail = state?.detail;
  if (state == null ||
      state.state != FieldStateKind.userCorrected ||
      detail == null ||
      !detail.containsKey('original')) {
    return null;
  }
  final original = detail['original'];
  final String text;
  if (original == null || '$original'.isEmpty) {
    text = AppStrings.analysisNotProvided;
  } else if (_moneyFields.contains(state.field)) {
    final value = DecimalAmount.tryParse('$original');
    text = value == null ? '$original' : formatAnalysisAmount(value, currency);
  } else if (state.field == AcquisitionField.acquiredOn) {
    text = formatAnalysisDate('$original');
  } else if (state.field == AcquisitionField.quantity) {
    text = '$original'.replaceFirst('.', ',');
  } else {
    text = '$original';
  }
  return AppStrings.analysisCorrectedFrom(
    text,
    analysisOriginLabel(state.provenance),
  );
}

/// `yyyy-MM-dd` as `dd/MM/yyyy`; other text unchanged.
String formatAnalysisDate(String localDate) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(localDate);
  if (match == null) return localDate;
  return '${match[3]}/${match[2]}/${match[1]}';
}
