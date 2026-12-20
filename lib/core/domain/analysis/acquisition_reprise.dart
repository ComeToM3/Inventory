import 'analysis_records.dart';

/// Pure planning of the acquisition reprise (V5-REF-07 §7.2, §7.3;
/// V5-DEV-02 §3.2–§3.4). Reads sources, never modifies them (I9); the
/// engine writes the plan in one transaction.

/// `purchase_events` row.
class RepriseEventSource {
  const RepriseEventSource({
    required this.id,
    required this.eventType,
    required this.quantity,
    required this.paidPriceCents,
    required this.destinationSpace,
    required this.destinationNodeId,
    required this.createdAt,
  });

  final String id;
  final String eventType;
  final int quantity;
  final int? paidPriceCents;
  final String? destinationSpace;
  final String? destinationNodeId;

  /// Stored timestamp (ISO 8601).
  final String createdAt;
}

/// Goods node carrying at least one legacy purchase field.
class RepriseLegacySource {
  const RepriseLegacySource({
    required this.nodeId,
    required this.purchaseDate,
    required this.purchasePriceCents,
    required this.purchasePlace,
    required this.quantity,
  });

  final String nodeId;
  final String? purchaseDate;
  final int? purchasePriceCents;
  final String? purchasePlace;
  final int? quantity;

  bool get hasAny =>
      purchaseDate != null ||
      purchasePriceCents != null ||
      (purchasePlace != null && purchasePlace!.trim().isNotEmpty);
}

/// `to_buy` acquisition reprised earlier: its event may be gone (S-12), but
/// it still takes part in the pair rule.
class ExistingToBuyAcquisition {
  const ExistingToBuyAcquisition({
    required this.sourceRef,
    required this.goodId,
    required this.acquiredOn,
    required this.amountCents,
  });

  final String sourceRef;
  final String goodId;
  final String? acquiredOn;
  final int? amountCents;
}

class PlannedFieldState {
  const PlannedFieldState({
    required this.field,
    required this.onLine,
    required this.detail,
  });

  final String field;
  final bool onLine;
  final Map<String, Object?> detail;
}

class PlannedAcquisition {
  const PlannedAcquisition({
    required this.origin,
    required this.sourceRef,
    required this.acquiredOn,
    required this.supplier,
    required this.reviewState,
    required this.duplicateOfToBuySourceRef,
    required this.subjectNodeId,
    required this.quantityValue,
    required this.lineAmount,
    required this.uncertainStates,
  });

  final AcquisitionOrigin origin;
  final String sourceRef;
  final String? acquiredOn;
  final String? supplier;
  final ReviewState reviewState;

  /// Source reference of the `to_buy` acquisition this one may duplicate.
  final String? duplicateOfToBuySourceRef;
  final String subjectNodeId;

  /// Whole quantity (scale 0) or null when the source has none.
  final int? quantityValue;

  /// Amount in cents (CAD, scale 2), or null when absent.
  final int? lineAmount;
  final List<PlannedFieldState> uncertainStates;

  String get sourceKey => repriseSourceKey(origin, sourceRef);
}

String repriseSourceKey(AcquisitionOrigin origin, String sourceRef) =>
    '${origin.storageValue}:$sourceRef';

class RepriseReport {
  RepriseReport({
    required this.toBuyCreated,
    required this.legacyCreated,
    required this.pairsFlagged,
    required this.eventsWithoutGood,
    required this.stockEvents,
    required this.alreadyProcessed,
  });

  final int toBuyCreated;
  final int legacyCreated;
  final int pairsFlagged;

  /// Acquire events towards Biens whose good no longer exists: not reprised.
  final int eventsWithoutGood;

  /// Acquire events towards Stock: outside Analyse, not reprised.
  final int stockEvents;

  /// Sources already reprised by an earlier run (present or deleted since).
  final int alreadyProcessed;

  Map<String, Object?> toJson() => {
    'to_buy': toBuyCreated,
    'legacy_fields': legacyCreated,
    'pairs_flagged': pairsFlagged,
    'events_without_good': eventsWithoutGood,
    'stock_events': stockEvents,
    'already_processed': alreadyProcessed,
  };
}

class ReprisePlan {
  const ReprisePlan(this.acquisitions, this.report);

  final List<PlannedAcquisition> acquisitions;
  final RepriseReport report;
}

const repriseReasonPriceScope = 'paid_price_scope_unknown';
const repriseReasonInvalidDate = 'invalid_source_date';

/// Plans what is missing. [processedKeys] lists sources reprised before
/// (journal): one that the user deleted since is not resurrected.
/// [existingKeys] lists sources present as acquisitions. [goodIds] lists
/// every goods item, active or withdrawn.
ReprisePlan planAcquisitionReprise({
  required List<RepriseEventSource> events,
  required List<RepriseLegacySource> legacy,
  required Set<String> processedKeys,
  required Set<String> existingKeys,
  required Set<String> goodIds,
  List<ExistingToBuyAcquisition> existingToBuy = const [],
}) {
  final planned = <PlannedAcquisition>[];
  var withoutGood = 0;
  var stock = 0;
  var already = 0;
  var pairs = 0;

  bool skip(String key) {
    if (processedKeys.contains(key) || existingKeys.contains(key)) {
      already++;
      return true;
    }
    return false;
  }

  // Purchase from À acheter per good, for the pair rule (earliest wins).
  final toBuyByGood = <String, ({String ref, String? date, int? amount})>{};
  for (final existing in existingToBuy) {
    toBuyByGood.putIfAbsent(
      existing.goodId,
      () => (
        ref: existing.sourceRef,
        date: existing.acquiredOn,
        amount: existing.amountCents,
      ),
    );
  }
  final sortedEvents = [...events]
    ..sort((a, b) {
      final byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });

  for (final event in sortedEvents) {
    if (event.eventType != 'acquire') continue;
    if (event.destinationSpace == 'stock') {
      stock++;
      continue;
    }
    if (event.destinationSpace != 'goods') continue;
    final good = event.destinationNodeId;
    if (good == null || !goodIds.contains(good)) {
      withoutGood++;
      continue;
    }
    toBuyByGood.putIfAbsent(
      good,
      () => (
        ref: event.id,
        date: localDateOf(event.createdAt),
        amount: event.paidPriceCents,
      ),
    );
    if (skip(repriseSourceKey(AcquisitionOrigin.toBuy, event.id))) continue;
    final paid = event.paidPriceCents;
    planned.add(
      PlannedAcquisition(
        origin: AcquisitionOrigin.toBuy,
        sourceRef: event.id,
        acquiredOn: localDateOf(event.createdAt),
        supplier: null,
        reviewState: ReviewState.confirmed,
        duplicateOfToBuySourceRef: null,
        subjectNodeId: good,
        quantityValue: event.quantity,
        lineAmount: paid,
        uncertainStates: [
          if (paid != null && event.quantity > 1)
            PlannedFieldState(
              field: AcquisitionField.lineAmount,
              onLine: true,
              detail: {
                'reason': repriseReasonPriceScope,
                'quantity': event.quantity,
              },
            ),
        ],
      ),
    );
  }

  final toBuyAvailable = {
    ...existingKeys,
    for (final p in planned) p.sourceKey,
  };

  for (final source in legacy) {
    if (!source.hasAny || !goodIds.contains(source.nodeId)) continue;
    if (skip(repriseSourceKey(AcquisitionOrigin.legacyFields, source.nodeId))) {
      continue;
    }
    final date = validLocalDate(source.purchaseDate);
    final states = <PlannedFieldState>[
      if (source.purchaseDate != null && date == null)
        PlannedFieldState(
          field: AcquisitionField.acquiredOn,
          onLine: false,
          detail: {
            'reason': repriseReasonInvalidDate,
            'original': source.purchaseDate,
          },
        ),
      if (source.purchasePriceCents != null && (source.quantity ?? 1) > 1)
        PlannedFieldState(
          field: AcquisitionField.lineAmount,
          onLine: true,
          detail: {
            'reason': repriseReasonPriceScope,
            'quantity': source.quantity,
          },
        ),
    ];

    String? duplicateOf;
    final toBuy = toBuyByGood[source.nodeId];
    if (toBuy != null &&
        toBuyAvailable.contains(
          repriseSourceKey(AcquisitionOrigin.toBuy, toBuy.ref),
        ) &&
        _indistinct(
          amountA: source.purchasePriceCents,
          amountB: toBuy.amount,
          dateA: date,
          dateB: toBuy.date,
        )) {
      duplicateOf = toBuy.ref;
      pairs++;
    }

    final place = source.purchasePlace?.trim();
    planned.add(
      PlannedAcquisition(
        origin: AcquisitionOrigin.legacyFields,
        sourceRef: source.nodeId,
        acquiredOn: date,
        supplier: place == null || place.isEmpty ? null : place,
        reviewState: duplicateOf == null
            ? ReviewState.confirmed
            : ReviewState.toReview,
        duplicateOfToBuySourceRef: duplicateOf,
        subjectNodeId: source.nodeId,
        quantityValue: null,
        lineAmount: source.purchasePriceCents,
        uncertainStates: states,
      ),
    );
  }

  return ReprisePlan(
    planned,
    RepriseReport(
      toBuyCreated: planned
          .where((p) => p.origin == AcquisitionOrigin.toBuy)
          .length,
      legacyCreated: planned
          .where((p) => p.origin == AcquisitionOrigin.legacyFields)
          .length,
      pairsFlagged: pairs,
      eventsWithoutGood: withoutGood,
      stockEvents: stock,
      alreadyProcessed: already,
    ),
  );
}

/// Nothing distinguishes the two sources: equal or one-sided amounts, and
/// equal or one-sided dates. Two different known values mean two purchases.
bool _indistinct({
  required int? amountA,
  required int? amountB,
  required String? dateA,
  required String? dateB,
}) {
  final amountsAgree = amountA == null || amountB == null || amountA == amountB;
  final datesAgree = dateA == null || dateB == null || dateA == dateB;
  return amountsAgree && datesAgree;
}

/// Local calendar date `yyyy-MM-dd` of a stored timestamp, or null.
String? localDateOf(String timestamp) {
  final parsed = DateTime.tryParse(timestamp);
  if (parsed == null) return null;
  final local = parsed.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}';
}

/// [raw] when it is a real `yyyy-MM-dd` date, otherwise null.
String? validLocalDate(String? raw) {
  if (raw == null) return null;
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(raw);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final parsed = DateTime(year, month, day);
  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    return null;
  }
  return raw;
}
