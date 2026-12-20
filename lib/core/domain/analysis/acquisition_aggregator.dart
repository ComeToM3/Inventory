import 'analysis_projection.dart';
import 'analysis_records.dart';
import 'decimal_amount.dart';

/// An amount with the states of the information it comes from (V5-REF-07
/// §3.2, §11). [value] null means nothing is known; an absent part of a sum
/// leaves the known part and marks the result [incomplete], never 0.
class MoneyAmount {
  const MoneyAmount({
    this.value,
    this.incomplete = false,
    this.uncertain = false,
    this.computed = false,
  });

  /// Nothing known.
  const MoneyAmount.absent() : this(incomplete: true);

  final DecimalAmount? value;

  /// At least one contributing amount is absent.
  final bool incomplete;

  /// At least one contributing amount is uncertain or proposed: "à vérifier".
  final bool uncertain;

  /// Calculated rather than read (quantity × unit price, sum of lines).
  final bool computed;

  MoneyAmount operator +(MoneyAmount other) => MoneyAmount(
    value: switch ((value, other.value)) {
      (null, null) => null,
      (final a?, null) => a,
      (null, final b?) => b,
      (final a?, final b?) => a + b,
    },
    incomplete: incomplete || other.incomplete,
    uncertain: uncertain || other.uncertain,
    computed: computed || other.computed,
  );

  MoneyAmount withFlags({bool uncertain = false, bool computed = false}) =>
      MoneyAmount(
        value: value,
        incomplete: incomplete,
        uncertain: this.uncertain || uncertain,
        computed: this.computed || computed,
      );

  @override
  String toString() =>
      '${value ?? '—'}'
      '${incomplete ? ' incomplet' : ''}'
      '${uncertain ? ' à vérifier' : ''}'
      '${computed ? ' calculé' : ''}';
}

/// Amounts kept apart per currency; no conversion ever happens.
class CurrencyTotals {
  CurrencyTotals([Map<String, MoneyAmount>? byCurrency])
    : byCurrency = byCurrency ?? {};

  final Map<String, MoneyAmount> byCurrency;

  bool get isEmpty => byCurrency.isEmpty;

  MoneyAmount? operator [](String currency) => byCurrency[currency];

  void add(String currency, MoneyAmount amount) {
    final current = byCurrency[currency];
    byCurrency[currency] = current == null ? amount : current + amount;
  }

  void addAll(CurrencyTotals other) {
    other.byCurrency.forEach(add);
  }

  /// Canadian dollar first, then the other currencies alphabetically.
  List<String> get currencies => byCurrency.keys.toList()
    ..sort((a, b) {
      if (a == b) return 0;
      if (a == 'CAD') return -1;
      if (b == 'CAD') return 1;
      return a.compareTo(b);
    });

  @override
  String toString() =>
      [for (final c in currencies) '$c ${byCurrency[c]}'].join(', ');
}

/// Active: at least one line on an active element. Historical: lines only
/// on withdrawn goods or ended elements. Unassigned: no attributed line.
enum AcquisitionStanding { active, historical, unassigned }

class AcquisitionBreakdown {
  const AcquisitionBreakdown({
    required this.acquisition,
    required this.standing,
    required this.total,
    required this.activeLines,
    required this.historicalLines,
    required this.unattributedLines,
    required this.nonVentilated,
  });

  final AcquisitionRecord acquisition;
  final AcquisitionStanding standing;
  final MoneyAmount total;
  final MoneyAmount activeLines;
  final MoneyAmount historicalLines;
  final MoneyAmount unattributedLines;

  /// Total minus all lines when the total is stated; null when no total is
  /// stated (nothing to compare). Never spread over the elements.
  final MoneyAmount? nonVentilated;

  String get currency => acquisition.currency;
}

class SpendingSummary {
  final total = CurrencyTotals();
  final activeLines = CurrencyTotals();
  final historicalLines = CurrencyTotals();
  final unattributedLines = CurrencyTotals();
  final nonVentilated = CurrencyTotals();
  final acquisitionIds = <String>[];

  void _add(AcquisitionBreakdown b) {
    acquisitionIds.add(b.acquisition.id);
    total.add(b.currency, b.total);
    if (b.activeLines.value != null || b.activeLines.incomplete) {
      activeLines.add(b.currency, b.activeLines);
    }
    if (b.historicalLines.value != null || b.historicalLines.incomplete) {
      historicalLines.add(b.currency, b.historicalLines);
    }
    if (b.unattributedLines.value != null || b.unattributedLines.incomplete) {
      unattributedLines.add(b.currency, b.unattributedLines);
    }
    final rest = b.nonVentilated;
    if (rest != null) nonVentilated.add(b.currency, rest);
  }
}

/// Financial rules of Analyse (V5-REF-06-C1 §3.8; V5-REF-07 §3.4, §11).
/// Acquisition cost only: the current value of goods is never read.
class AcquisitionAggregator {
  AcquisitionAggregator(this.projection);

  final AnalysisProjection projection;

  AnalysisSnapshot get snapshot => projection.snapshot;

  /// Acquisitions counted in every total: not proposed, and not the
  /// to-review side of a possible duplicate pair, which is counted once on
  /// the acquisition it designates until the user resolves it.
  late final Set<String> countedAcquisitionIds = {
    for (final acquisition in snapshot.acquisitions)
      if (acquisition.reviewState != ReviewState.proposed &&
          !isExcludedDuplicate(acquisition))
        acquisition.id,
  };

  bool isExcludedDuplicate(AcquisitionRecord acquisition) {
    final target = acquisition.duplicateOfId;
    if (acquisition.reviewState != ReviewState.toReview || target == null) {
      return false;
    }
    final other = snapshot.acquisitionsById[target];
    return other != null && other.reviewState != ReviewState.proposed;
  }

  bool _flagged(String acquisitionId, String? lineId, String field) {
    final state = snapshot.stateOf(acquisitionId, lineId, field)?.state;
    return state == FieldStateKind.uncertain || state == FieldStateKind.proposed;
  }

  /// Line amount, otherwise quantity × unit amount (computed), otherwise
  /// absent; the line tax is added when present.
  MoneyAmount lineCost(AcquisitionLineRecord line) {
    final acquisition = snapshot.acquisitionsById[line.acquisitionId]!;
    final a = acquisition.id;
    MoneyAmount base;
    if (line.lineAmount != null) {
      base = MoneyAmount(
        value: acquisition.amount(line.lineAmount),
        uncertain: _flagged(a, line.id, AcquisitionField.lineAmount),
      );
    } else if (line.quantity != null && line.unitAmount != null) {
      base = MoneyAmount(
        value: line.quantity! * acquisition.amount(line.unitAmount)!,
        computed: true,
        uncertain:
            _flagged(a, line.id, AcquisitionField.quantity) ||
            _flagged(a, line.id, AcquisitionField.unitAmount),
      );
    } else {
      base = const MoneyAmount.absent();
    }
    if (line.lineTax == null) return base;
    return base +
        MoneyAmount(
          value: acquisition.amount(line.lineTax),
          uncertain: _flagged(a, line.id, AcquisitionField.lineTax),
        );
  }

  /// Stated total; otherwise subtotal plus tax and fees (computed,
  /// incomplete when one of them is absent); otherwise the sum of the lines
  /// (computed); otherwise absent.
  MoneyAmount acquisitionTotal(AcquisitionRecord acquisition) {
    final a = acquisition.id;
    if (acquisition.total != null) {
      return MoneyAmount(
        value: acquisition.amount(acquisition.total),
        uncertain: _flagged(a, null, AcquisitionField.totalAmount),
      );
    }
    if (acquisition.subtotal != null) {
      MoneyAmount part(int? units, String field) => units == null
          ? const MoneyAmount.absent()
          : MoneyAmount(
              value: acquisition.amount(units),
              uncertain: _flagged(a, null, field),
            );
      return (part(acquisition.subtotal, AcquisitionField.subtotalAmount) +
              part(acquisition.tax, AcquisitionField.taxAmount) +
              part(acquisition.fees, AcquisitionField.feesAmount))
          .withFlags(computed: true);
    }
    final lines = snapshot.linesByAcquisition[a] ?? const [];
    if (lines.isEmpty) return const MoneyAmount.absent();
    return lines.map(lineCost).reduce((x, y) => x + y).withFlags(computed: true);
  }

  bool _isActiveSubject(String id) {
    final node = snapshot.nodes[id];
    return node != null && node.isActive && node.isAcquisitionSubject;
  }

  AcquisitionBreakdown breakdown(AcquisitionRecord acquisition) {
    final lines = snapshot.linesByAcquisition[acquisition.id] ?? const [];
    var active = const MoneyAmount();
    var historical = const MoneyAmount();
    var unattributed = const MoneyAmount();
    var all = const MoneyAmount();
    var hasActive = false;
    var hasHistorical = false;
    for (final line in lines) {
      final cost = lineCost(line);
      all = all + cost;
      final subject = line.subjectNodeId;
      if (subject == null) {
        unattributed = unattributed + cost;
      } else if (_isActiveSubject(subject)) {
        hasActive = true;
        active = active + cost;
      } else {
        hasHistorical = true;
        historical = historical + cost;
      }
    }
    final total = acquisitionTotal(acquisition);
    MoneyAmount? rest;
    if (acquisition.total != null) {
      rest = lines.isEmpty
          ? total
          : all.incomplete || total.value == null
          ? MoneyAmount(incomplete: true, uncertain: total.uncertain || all.uncertain)
          : MoneyAmount(
              value: total.value! - all.value!,
              uncertain: total.uncertain || all.uncertain,
              computed: true,
            );
    }
    return AcquisitionBreakdown(
      acquisition: acquisition,
      standing: hasActive
          ? AcquisitionStanding.active
          : hasHistorical
          ? AcquisitionStanding.historical
          : AcquisitionStanding.unassigned,
      total: total,
      activeLines: active,
      historicalLines: historical,
      unattributedLines: unattributed,
      nonVentilated: rest,
    );
  }

  late final List<AcquisitionBreakdown> countedBreakdowns = [
    for (final acquisition in snapshot.acquisitions)
      if (countedAcquisitionIds.contains(acquisition.id)) breakdown(acquisition),
  ];

  /// Cost carried by [nodeId]'s own lines, per currency. Ancestors and
  /// groupings have none.
  CurrencyTotals ownCost(String nodeId) {
    final totals = CurrencyTotals();
    for (final line in snapshot.lines) {
      if (line.subjectNodeId != nodeId) continue;
      if (!countedAcquisitionIds.contains(line.acquisitionId)) continue;
      final acquisition = snapshot.acquisitionsById[line.acquisitionId]!;
      totals.add(acquisition.currency, lineCost(line));
    }
    return totals;
  }

  /// [nodeId]'s own cost plus that of its visible descendants in Analyse
  /// (goods, hosted elements, own structure). Each line belongs to one
  /// subject, so a multi-element acquisition is never counted twice.
  CurrencyTotals branchCost(String nodeId) {
    final totals = ownCost(nodeId);
    for (final id in projection.descendantsOf(nodeId)) {
      totals.addAll(ownCost(id));
    }
    return totals;
  }

  SpendingSummary _summary(bool Function(AcquisitionBreakdown) include) {
    final summary = SpendingSummary();
    for (final b in countedBreakdowns) {
      if (include(b)) summary._add(b);
    }
    return summary;
  }

  /// Total of the Analyse root: acquisitions with at least one line on an
  /// active element, decomposed into active lines, lines of historical
  /// elements in those acquisitions, unattributed lines and non-ventilated.
  SpendingSummary activeSpending() =>
      _summary((b) => b.standing == AcquisitionStanding.active);

  /// Acquisitions of withdrawn goods and ended elements only.
  SpendingSummary historicalSpending() =>
      _summary((b) => b.standing == AcquisitionStanding.historical);

  /// Acquisitions without any attributed line.
  SpendingSummary unassignedSpending() =>
      _summary((b) => b.standing == AcquisitionStanding.unassigned);

  /// Every counted acquisition, active and historical alike; restricted to
  /// [from]..[to] (inclusive `yyyy-MM-dd`) when given. Undated acquisitions
  /// are left out of a period and reported by [undatedSpending].
  SpendingSummary cumulativeSpending({String? from, String? to}) {
    if (from == null && to == null) return _summary((_) => true);
    return _summary((b) {
      final date = b.acquisition.acquiredOn;
      if (date == null) return false;
      if (from != null && date.compareTo(from) < 0) return false;
      if (to != null && date.compareTo(to) > 0) return false;
      return true;
    });
  }

  SpendingSummary undatedSpending() =>
      _summary((b) => b.acquisition.acquiredOn == null);
}
