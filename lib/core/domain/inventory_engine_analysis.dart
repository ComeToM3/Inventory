part of 'inventory_engine.dart';

/// Line of an acquisition being written. Amounts are in the acquisition's
/// currency; absent stays null.
class AcquisitionLineDraft {
  const AcquisitionLineDraft({
    this.existingLineId,
    this.subjectNodeId,
    this.description,
    this.reference,
    this.quantity,
    this.quantityUnit,
    this.unitAmount,
    this.lineAmount,
    this.lineTax,
  });

  /// Keeps the identity (and recorded states) of an existing line.
  final String? existingLineId;

  /// Active good or Analyse element; null for an unattributed line.
  final String? subjectNodeId;
  final String? description;
  final String? reference;
  final DecimalAmount? quantity;
  final String? quantityUnit;
  final DecimalAmount? unitAmount;
  final DecimalAmount? lineAmount;
  final DecimalAmount? lineTax;
}

class AcquisitionDraft {
  const AcquisitionDraft({
    this.acquiredOn,
    this.supplier,
    this.reference,
    this.currency = 'CAD',
    this.subtotal,
    this.tax,
    this.fees,
    this.total,
    this.lines = const [],
  });

  /// Local date `yyyy-MM-dd`.
  final String? acquiredOn;
  final String? supplier;
  final String? reference;

  /// ISO 4217 code.
  final String currency;
  final DecimalAmount? subtotal;
  final DecimalAmount? tax;
  final DecimalAmount? fees;
  final DecimalAmount? total;
  final List<AcquisitionLineDraft> lines;
}

/// Analyse business operations (V5-REF-07 §5; V5-DEV-02 §3.7). Each one is
/// a single [InventoryEngine._run] transaction. Not exposed in the interface
/// before its mandate (E3, E4).
extension InventoryAnalysisOperations on InventoryEngine {
  static const repriseJournalKey = 'analysis.reprise.v1';

  /// Ordinary Analyse grouping receiving elements whose host disappears
  /// (V5-REF-06-C1 §3.3). Renamable and removable like any grouping.
  static const servicesGroupId = '00000000-0000-4000-8000-000000000030';
  static const servicesGroupName = 'Services';

  static const _defaultAmountScale = 2;
  static const _maxScale = 6;

  // --- Reads ---------------------------------------------------------------

  Future<AnalysisSnapshot> loadAnalysisSnapshot() =>
      _run(_readAnalysisSnapshot);

  Future<AnalysisProjection> loadAnalysisProjection() => _run(() async {
    return AnalysisProjection(
      await _readAnalysisSnapshot(),
      goodsRootId: PermanentRoots.goodsId,
      analysisRootId: PermanentRoots.analysisId,
    );
  });

  /// Analyse as displayed (V5-DEV-03): projection, visible nodes, names and
  /// reprise journal in one transaction. A read writes nothing: the Analyse
  /// root is ensured by the space itself, like the other permanent roots
  /// (S-57, V5-DEV-05).
  Future<AnalysisView> loadAnalysisView() => _run(() async {
    final (snapshot, rows) = await _readAnalysisSources();
    final projection = AnalysisProjection(
      snapshot,
      goodsRootId: PermanentRoots.goodsId,
      analysisRootId: PermanentRoots.analysisId,
    );
    final visible = {
      PermanentRoots.analysisId,
      ...projection.visibleGoodsIds,
      ...projection.activeAnalysisNodeIds,
    };
    final journalRaw = await _readPreference(repriseJournalKey);
    return AnalysisView(
      projection: projection,
      nodes: {
        for (final row in rows)
          if (visible.contains(row.id) &&
              row.status == NodeStatus.active.storageValue)
            row.id: _toNode(row),
      },
      names: {for (final row in rows) row.id: row.name},
      repriseJournal: journalRaw == null ? null : _decodeObject(journalRaw),
    );
  });

  /// Emits after each committed write to what Analyse reads, so a view can
  /// tell whether a reload would show anything new.
  Stream<void> watchAnalysisSources() => _db
      .tableUpdates(
        TableUpdateQuery.onAllTables([
          _db.nodes,
          _db.acquisitions,
          _db.acquisitionLines,
          _db.acquisitionFieldStates,
          _db.documents,
          _db.documentLinks,
          _db.appPreferences,
        ]),
      )
      .map((_) {});

  /// Decoded reprise journal, or null before the first reprise.
  Future<Map<String, Object?>?> readRepriseJournal() => _run(() async {
    final raw = await _readPreference(repriseJournalKey);
    return raw == null ? null : _decodeObject(raw);
  });

  // --- Reprise -------------------------------------------------------------

  /// Reprises the acquisitions still missing (V5-REF-07 §7.2). Idempotent;
  /// one transaction with its journal; sources are only read (I9).
  Future<RepriseReport> runAcquisitionReprise() => _run(() => _reprise());

  Future<RepriseReport> _reprise({String? onlyNeedId}) async {
    final inventoryId = await _requireInventoryId();
    final journalRaw = await _readPreference(repriseJournalKey);
    final journal = journalRaw == null ? null : _decodeObject(journalRaw);
    final processed = <String>{
      for (final key in (journal?['processed'] as List?) ?? const [])
        if (key is String) key,
    };

    final eventQuery = _db.select(_db.purchaseEvents)
      ..where((e) => e.inventoryId.equals(inventoryId));
    if (onlyNeedId != null) {
      eventQuery.where((e) => e.needNodeId.equals(onlyNeedId));
    }
    final events = [
      for (final e in await eventQuery.get())
        RepriseEventSource(
          id: e.id,
          eventType: e.eventType,
          quantity: e.quantity,
          paidPriceCents: e.paidPriceCents,
          destinationSpace: e.destinationSpace,
          destinationNodeId: e.destinationNodeId,
          createdAt: e.createdAt,
        ),
    ];
    final goods =
        await (_db.select(_db.nodes)..where(
              (n) =>
                  n.inventoryId.equals(inventoryId) &
                  n.space.equals(InventorySpace.goods.storageValue) &
                  n.nodeType.isNotValue(NodeType.location.storageValue),
            ))
            .get();
    final legacy = onlyNeedId != null
        ? const <RepriseLegacySource>[]
        : [
            for (final n in goods)
              RepriseLegacySource(
                nodeId: n.id,
                purchaseDate: n.purchaseDate,
                purchasePriceCents: n.purchasePriceCents,
                purchasePlace: n.purchasePlace,
                quantity: n.quantity,
              ),
          ];
    final existing = await (_db.select(
      _db.acquisitions,
    )..where((a) => a.inventoryId.equals(inventoryId))).get();
    final existingKeys = <String>{};
    final existingIds = <String, String>{};
    final existingToBuy = <ExistingToBuyAcquisition>[];
    for (final a in existing) {
      final ref = a.sourceRef;
      if (ref == null) continue;
      final origin = AcquisitionOrigin.parse(a.origin);
      final key = repriseSourceKey(origin, ref);
      existingKeys.add(key);
      existingIds[key] = a.id;
      if (origin == AcquisitionOrigin.toBuy) {
        final line =
            await (_db.select(_db.acquisitionLines)
                  ..where((l) => l.acquisitionId.equals(a.id))
                  ..orderBy([(l) => OrderingTerm.asc(l.sortIndex)])
                  ..limit(1))
                .getSingleOrNull();
        final good = line?.subjectNodeId;
        if (good != null) {
          existingToBuy.add(
            ExistingToBuyAcquisition(
              sourceRef: ref,
              goodId: good,
              acquiredOn: a.acquiredOn,
              amountCents: a.amountScale == 2 ? line!.lineAmount : null,
            ),
          );
        }
      }
    }

    final plan = planAcquisitionReprise(
      events: events,
      legacy: legacy,
      processedKeys: processed,
      existingKeys: existingKeys,
      goodIds: {for (final n in goods) n.id},
      existingToBuy: existingToBuy,
    );

    final now = _timestamp();
    // `to_buy` first: a legacy duplicate designates its acquisition.
    final ordered = [
      ...plan.acquisitions.where((p) => p.origin == AcquisitionOrigin.toBuy),
      ...plan.acquisitions.where((p) => p.origin != AcquisitionOrigin.toBuy),
    ];
    for (final p in ordered) {
      final id = _generateId();
      final duplicateRef = p.duplicateOfToBuySourceRef;
      await _db
          .into(_db.acquisitions)
          .insert(
            AcquisitionsCompanion.insert(
              id: id,
              inventoryId: inventoryId,
              acquiredOn: Value(p.acquiredOn),
              supplier: Value(p.supplier),
              currency: const Value('CAD'),
              amountScale: const Value(_defaultAmountScale),
              origin: p.origin.storageValue,
              sourceRef: Value(p.sourceRef),
              reviewState: Value(p.reviewState.storageValue),
              duplicateOfId: Value(
                duplicateRef == null
                    ? null
                    : existingIds[repriseSourceKey(
                        AcquisitionOrigin.toBuy,
                        duplicateRef,
                      )],
              ),
              createdAt: now,
              updatedAt: now,
            ),
          );
      existingIds[p.sourceKey] = id;
      final lineId = _generateId();
      await _db
          .into(_db.acquisitionLines)
          .insert(
            AcquisitionLinesCompanion.insert(
              id: lineId,
              inventoryId: inventoryId,
              acquisitionId: id,
              subjectNodeId: Value(p.subjectNodeId),
              quantityValue: Value(p.quantityValue),
              quantityScale: Value(p.quantityValue == null ? null : 0),
              lineAmount: Value(p.lineAmount),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (final state in p.uncertainStates) {
        await _insertFieldState(
          inventoryId: inventoryId,
          acquisitionId: id,
          lineId: state.onLine ? lineId : null,
          field: state.field,
          state: FieldStateKind.uncertain,
          provenance: p.origin,
          detail: state.detail,
        );
      }
      processed.add(p.sourceKey);
    }

    // A source present as an acquisition (written by [acquireNeed], or
    // restored) is processed too: deleting it later never resurrects it.
    final unmarked = existingKeys.difference(processed);
    processed.addAll(unmarked);

    if (journal?['first_run'] == null ||
        plan.acquisitions.isNotEmpty ||
        unmarked.isNotEmpty) {
      final report = plan.report.toJson()..['at'] = now;
      await _db
          .into(_db.appPreferences)
          .insertOnConflictUpdate(
            AppPreferencesCompanion.insert(
              key: repriseJournalKey,
              value: jsonEncode({
                'version': 1,
                'first_run': journal?['first_run'] ?? report,
                'last_run': report,
                'processed': processed.toList()..sort(),
              }),
            ),
          );
    }
    return plan.report;
  }

  // --- Acquisitions --------------------------------------------------------

  /// Creates an acquisition with its lines (manual entry). Returns its id.
  Future<String> createAcquisition(AcquisitionDraft draft) =>
      _run(() => _createAcquisition(draft));

  /// Replaces the content of an acquisition. A changed value that came from
  /// a reprise, a document or the engine, or that was uncertain, is marked
  /// `user_corrected` and its first original value is kept (V5-REF-07 §5.2).
  Future<void> updateAcquisition(String acquisitionId, AcquisitionDraft draft) =>
      _run(() => _updateAcquisition(acquisitionId, draft));

  /// Validates an acquisition sheet in one transaction (V5-REF-07 §8):
  /// content first, then its documents. [documents] is the complete set to
  /// associate: a kept or existing original by [NodeDocumentWrite.existingId]
  /// (an unlinked one from « À traiter » included), a new one already
  /// promoted to its final path. An association left out is only removed;
  /// the original stays (I7). Returns the acquisition id.
  Future<String> saveAcquisition({
    String? acquisitionId,
    required AcquisitionDraft draft,
    List<NodeDocumentWrite> documents = const [],
  }) => _run(() async {
    final id = acquisitionId ?? await _createAcquisition(draft);
    if (acquisitionId != null) await _updateAcquisition(acquisitionId, draft);
    final inventoryId = await _requireInventoryId();
    final current = await (_db.select(
      _db.documentLinks,
    )..where((l) => l.acquisitionId.equals(id))).get();
    final wanted = {
      for (final doc in documents)
        if (doc.existingId != null) doc.existingId!,
    };
    for (final link in current) {
      if (wanted.contains(link.documentId)) continue;
      await (_db.delete(
        _db.documentLinks,
      )..where((l) => l.id.equals(link.id))).go();
    }
    final linked = {for (final link in current) link.documentId: link};
    final now = _timestamp();
    for (var i = 0; i < documents.length; i++) {
      final spec = documents[i];
      var documentId = spec.existingId;
      if (documentId == null) {
        documentId = await _insertDocument(
          inventoryId: inventoryId,
          spec: spec,
          now: now,
        );
      } else {
        final row = await _requireDocument(documentId);
        final qualification = spec.qualification;
        if (qualification != null &&
            qualification.storageValue != row.qualification) {
          await (_db.update(
            _db.documents,
          )..where((d) => d.id.equals(documentId!))).write(
            DocumentsCompanion(
              qualification: Value(qualification.storageValue),
              updatedAt: Value(now),
            ),
          );
        }
      }
      final link = linked[documentId];
      if (link != null) {
        if (link.sortIndex != i) {
          await (_db.update(_db.documentLinks)
                ..where((l) => l.id.equals(link.id)))
              .write(DocumentLinksCompanion(sortIndex: Value(i)));
        }
        continue;
      }
      await _db
          .into(_db.documentLinks)
          .insert(
            DocumentLinksCompanion.insert(
              id: _generateId(),
              inventoryId: inventoryId,
              documentId: documentId,
              acquisitionId: Value(id),
              sortIndex: Value(i),
              createdAt: now,
            ),
          );
    }
    return id;
  });

  Future<String> _createAcquisition(AcquisitionDraft draft) async {
    final inventoryId = await _requireInventoryId();
    final encoded = await _encodeDraft(draft);
    final id = _generateId();
    final now = _timestamp();
    await _db
        .into(_db.acquisitions)
        .insert(
          AcquisitionsCompanion.insert(
            id: id,
            inventoryId: inventoryId,
            acquiredOn: Value(encoded.acquiredOn),
            supplier: Value(encoded.supplier),
            reference: Value(encoded.reference),
            currency: Value(encoded.currency),
            amountScale: Value(encoded.scale),
            subtotalAmount: Value(encoded.subtotal),
            taxAmount: Value(encoded.tax),
            feesAmount: Value(encoded.fees),
            totalAmount: Value(encoded.total),
            origin: AcquisitionOrigin.manual.storageValue,
            createdAt: now,
            updatedAt: now,
          ),
        );
    for (var i = 0; i < encoded.lines.length; i++) {
      await _insertLine(inventoryId, id, encoded.lines[i], i, now);
    }
    await _confirmSubjects(encoded.lines);
    return id;
  }

  Future<void> _updateAcquisition(
    String acquisitionId,
    AcquisitionDraft draft,
  ) async {
        final row = await _requireAcquisition(acquisitionId);
        final oldLines = {
          for (final l in await (_db.select(
            _db.acquisitionLines,
          )..where((l) => l.acquisitionId.equals(acquisitionId))).get())
            l.id: l,
        };
        final encoded = await _encodeDraft(draft, keptSubjects: oldLines);
        final origin = AcquisitionOrigin.parse(row.origin);
        final states = await (_db.select(
          _db.acquisitionFieldStates,
        )..where((s) => s.acquisitionId.equals(acquisitionId))).get();
        final now = _timestamp();

        String? money(int? units, int scale) =>
            units == null ? null : DecimalAmount.fromInt(units, scale).toString();

        Future<void> track(
          String? lineId,
          String field,
          String? before,
          String? after,
        ) async {
          if (before == after) return;
          AcquisitionFieldStateRow? state;
          for (final s in states) {
            if (s.lineId == lineId && s.field == field) state = s;
          }
          final kind = state == null ? null : FieldStateKind.parse(state.state);
          if (kind == FieldStateKind.userCorrected) return;
          if (origin == AcquisitionOrigin.manual && state == null) return;
          final detail = <String, Object?>{'original': before};
          if (state != null) {
            detail['previous_state'] = state.state;
            final previous = _decodeObject(state.detail);
            if (previous != null) detail['previous_detail'] = previous;
            await (_db.delete(
              _db.acquisitionFieldStates,
            )..where((s) => s.id.equals(state!.id))).go();
          }
          await _insertFieldState(
            inventoryId: row.inventoryId,
            acquisitionId: acquisitionId,
            lineId: lineId,
            field: field,
            state: FieldStateKind.userCorrected,
            provenance: state == null
                ? origin
                : AcquisitionOrigin.parse(state.provenance),
            detail: detail,
          );
        }

        final oldScale = row.amountScale;
        final newScale = encoded.scale;
        await track(null, AcquisitionField.acquiredOn, row.acquiredOn, encoded.acquiredOn);
        await track(null, AcquisitionField.supplier, row.supplier, encoded.supplier);
        await track(null, AcquisitionField.reference, row.reference, encoded.reference);
        await track(
          null,
          AcquisitionField.subtotalAmount,
          money(row.subtotalAmount, oldScale),
          money(encoded.subtotal, newScale),
        );
        await track(
          null,
          AcquisitionField.taxAmount,
          money(row.taxAmount, oldScale),
          money(encoded.tax, newScale),
        );
        await track(
          null,
          AcquisitionField.feesAmount,
          money(row.feesAmount, oldScale),
          money(encoded.fees, newScale),
        );
        await track(
          null,
          AcquisitionField.totalAmount,
          money(row.totalAmount, oldScale),
          money(encoded.total, newScale),
        );

        await (_db.update(
          _db.acquisitions,
        )..where((a) => a.id.equals(acquisitionId))).write(
          AcquisitionsCompanion(
            acquiredOn: Value(encoded.acquiredOn),
            supplier: Value(encoded.supplier),
            reference: Value(encoded.reference),
            currency: Value(encoded.currency),
            amountScale: Value(newScale),
            subtotalAmount: Value(encoded.subtotal),
            taxAmount: Value(encoded.tax),
            feesAmount: Value(encoded.fees),
            totalAmount: Value(encoded.total),
            updatedAt: Value(now),
          ),
        );

        final kept = <String>{};
        for (var i = 0; i < encoded.lines.length; i++) {
          final line = encoded.lines[i];
          final existingId = line.existingLineId;
          if (existingId == null) {
            await _insertLine(row.inventoryId, acquisitionId, line, i, now);
            continue;
          }
          final old = oldLines[existingId];
          if (old == null) {
            throw const InventoryException(
              InventoryErrorCode.invalidAcquisitionData,
            );
          }
          kept.add(existingId);
          String? quantity(int? value, int? scale) => value == null
              ? null
              : '${DecimalAmount.fromInt(value, scale ?? 0)}'
                    '${old.quantityUnit == null ? '' : ' ${old.quantityUnit}'}';
          await track(existingId, AcquisitionField.description, old.description, line.description);
          await track(
            existingId,
            AcquisitionField.quantity,
            quantity(old.quantityValue, old.quantityScale),
            line.quantityValue == null
                ? null
                : '${DecimalAmount.fromInt(line.quantityValue!, line.quantityScale!)}'
                      '${line.quantityUnit == null ? '' : ' ${line.quantityUnit}'}',
          );
          await track(
            existingId,
            AcquisitionField.unitAmount,
            money(old.unitAmount, oldScale),
            money(line.unitAmount, newScale),
          );
          await track(
            existingId,
            AcquisitionField.lineAmount,
            money(old.lineAmount, oldScale),
            money(line.lineAmount, newScale),
          );
          await track(
            existingId,
            AcquisitionField.lineTax,
            money(old.lineTax, oldScale),
            money(line.lineTax, newScale),
          );
          await (_db.update(
            _db.acquisitionLines,
          )..where((l) => l.id.equals(existingId))).write(
            AcquisitionLinesCompanion(
              subjectNodeId: Value(line.subjectNodeId),
              description: Value(line.description),
              reference: Value(line.reference),
              quantityValue: Value(line.quantityValue),
              quantityScale: Value(line.quantityScale),
              quantityUnit: Value(line.quantityUnit),
              unitAmount: Value(line.unitAmount),
              lineAmount: Value(line.lineAmount),
              lineTax: Value(line.lineTax),
              sortIndex: Value(i),
              updatedAt: Value(now),
            ),
          );
        }
        for (final id in oldLines.keys) {
          if (kept.contains(id)) continue;
          await (_db.delete(
            _db.acquisitionLines,
          )..where((l) => l.id.equals(id))).go();
        }
        await _confirmSubjects(encoded.lines);
  }

  /// Deletes an acquisition, its lines and states. Its document links are
  /// removed; the documents stay (I7) and may reach « À traiter ».
  Future<void> deleteAcquisition(String acquisitionId) => _run(() async {
    await _requireAcquisition(acquisitionId);
    await _deleteAcquisitionRow(acquisitionId);
  });

  /// Resolves a possible duplicate: the two acquisitions are distinct and
  /// both counted.
  Future<void> confirmDistinctAcquisition(String acquisitionId) =>
      _run(() async {
        await _requireAcquisition(acquisitionId);
        await (_db.update(
          _db.acquisitions,
        )..where((a) => a.id.equals(acquisitionId))).write(
          AcquisitionsCompanion(
            reviewState: Value(ReviewState.confirmed.storageValue),
            duplicateOfId: const Value(null),
            updatedAt: Value(_timestamp()),
          ),
        );
      });

  // --- Documents -----------------------------------------------------------

  /// Associates a document with a good, an Analyse element or an
  /// acquisition (exactly one target). Returns the link id; an existing
  /// identical association is returned unchanged.
  Future<String> linkDocument(
    String documentId, {
    String? nodeId,
    String? acquisitionId,
  }) => _run(() async {
    if ((nodeId == null) == (acquisitionId == null)) {
      throw const InventoryException(InventoryErrorCode.invalidAcquisitionData);
    }
    final document = await _requireDocument(documentId);
    if (nodeId != null) {
      final node = await _requireNode(nodeId);
      _requireActive(node);
      if (!_isAcquisitionSubjectRow(node)) {
        throw const InventoryException(InventoryErrorCode.requiresItem);
      }
    } else {
      await _requireAcquisition(acquisitionId!);
    }
    final existing =
        await (_db.select(_db.documentLinks)..where(
              (l) =>
                  l.documentId.equals(documentId) &
                  (nodeId != null
                      ? l.nodeId.equals(nodeId)
                      : l.acquisitionId.equals(acquisitionId!)),
            ))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    final count =
        await (_db.select(_db.documentLinks)..where(
              (l) => nodeId != null
                  ? l.nodeId.equals(nodeId)
                  : l.acquisitionId.equals(acquisitionId!),
            ))
            .get();
    final id = _generateId();
    await _db
        .into(_db.documentLinks)
        .insert(
          DocumentLinksCompanion.insert(
            id: id,
            inventoryId: document.inventoryId,
            documentId: documentId,
            nodeId: Value(nodeId),
            acquisitionId: Value(acquisitionId),
            sortIndex: Value(count.length),
            createdAt: _timestamp(),
          ),
        );
    if (nodeId != null) await _confirmBranch(nodeId);
    return id;
  });

  /// Removes one association; the document is never deleted (I7).
  Future<void> unlinkDocument(String linkId) => _run(() async {
    final deleted = await (_db.delete(
      _db.documentLinks,
    )..where((l) => l.id.equals(linkId))).go();
    if (deleted == 0) {
      throw const InventoryException(InventoryErrorCode.documentNotFound);
    }
  });

  /// Qualifies or requalifies a document, independently of its links.
  Future<void> qualifyDocument(
    String documentId,
    DocumentQualification qualification,
  ) => _run(() async {
    await _requireDocument(documentId);
    await (_db.update(
      _db.documents,
    )..where((d) => d.id.equals(documentId))).write(
      DocumentsCompanion(
        qualification: Value(qualification.storageValue),
        updatedAt: Value(_timestamp()),
      ),
    );
  });

  /// Explicit deletion: every association is removed, then the row. Returns
  /// the relative path, to delete from disk after the commit.
  Future<String> deleteDocument(String documentId) => _run(() async {
    final document = await _requireDocument(documentId);
    await (_db.delete(
      _db.documentLinks,
    )..where((l) => l.documentId.equals(documentId))).go();
    await (_db.delete(
      _db.documents,
    )..where((d) => d.id.equals(documentId))).go();
    return document.relPath;
  });

  /// Adds a new original, already promoted to its final path, and associates
  /// it with exactly one target (good, Analyse element or acquisition).
  /// Returns the document id.
  Future<String> addDocument(
    NodeDocumentWrite spec, {
    String? nodeId,
    String? acquisitionId,
  }) => _run(() async {
    if (spec.existingId != null) {
      throw const InventoryException(InventoryErrorCode.invalidAcquisitionData);
    }
    final inventoryId = await _requireInventoryId();
    final documentId = await _insertDocument(
      inventoryId: inventoryId,
      spec: spec,
      now: _timestamp(),
    );
    await linkDocument(
      documentId,
      nodeId: nodeId,
      acquisitionId: acquisitionId,
    );
    return documentId;
  });

  /// Consequences of an error deletion of [nodeId] (V5-REF-07 §5.3), read
  /// before asking for confirmation. Writes nothing.
  Future<NodeDeletionImpact> readDeletionImpact(String nodeId) =>
      _run(() async {
        await _requireNode(nodeId);
        final lines = await (_db.select(
          _db.acquisitionLines,
        )..where((l) => l.subjectNodeId.equals(nodeId))).get();
        final removed = <String>{};
        var shared = 0;
        for (final acquisitionId in {for (final l in lines) l.acquisitionId}) {
          final other =
              await (_db.select(_db.acquisitionLines)
                    ..where(
                      (l) =>
                          l.acquisitionId.equals(acquisitionId) &
                          (l.subjectNodeId.isNull() |
                              l.subjectNodeId.isNotValue(nodeId)),
                    )
                    ..limit(1))
                  .getSingleOrNull();
          if (other == null) {
            removed.add(acquisitionId);
          } else {
            shared++;
          }
        }
        final released = await (_db.select(_db.documentLinks)..where(
              (l) =>
                  l.nodeId.equals(nodeId) |
                  (removed.isEmpty
                      ? const Constant(false)
                      : l.acquisitionId.isIn(removed)),
            ))
            .get();
        final releasedIds = {for (final l in released) l.id};
        final documents = {for (final l in released) l.documentId};
        var toPending = 0;
        for (final documentId in documents) {
          final remaining = await (_db.select(
            _db.documentLinks,
          )..where((l) => l.documentId.equals(documentId))).get();
          if (remaining.every((l) => releasedIds.contains(l.id))) toPending++;
        }
        final hosted = await (_db.select(_db.nodes)..where(
              (n) =>
                  n.hostNodeId.equals(nodeId) &
                  n.status.equals(NodeStatus.active.storageValue),
            ))
            .get();
        return NodeDeletionImpact(
          removedAcquisitions: removed.length,
          sharedAcquisitions: shared,
          keptDocuments: documents.length,
          documentsToPending: toPending,
          rehostedElements: hosted.length,
        );
      });

  // --- Analyse structure ---------------------------------------------------

  /// Grouping of the own structure; under the Analyse root by default.
  Future<String> createAnalysisGroup(String name, {String? parentId}) =>
      _run(() async {
        final root = await _ensurePermanentRoot(InventorySpace.analysis);
        return _insertAnalysisNode(
          name: name,
          type: NodeType.location,
          parentId: parentId ?? root.id,
          hostNodeId: null,
        );
      });

  /// Immaterial element: hosted on a good, placed in a grouping, or put in
  /// « Services » when neither is given.
  Future<String> createAnalysisItem(
    String name, {
    String? parentId,
    String? hostNodeId,
  }) => _run(() async {
    if (parentId != null && hostNodeId != null) {
      throw const InventoryException(InventoryErrorCode.invalidAnalysisHost);
    }
    final root = await _ensurePermanentRoot(InventorySpace.analysis);
    if (hostNodeId != null) await _requireHost(hostNodeId);
    return _insertAnalysisNode(
      name: name,
      type: NodeType.item,
      parentId: hostNodeId != null
          ? root.id
          : parentId ?? await _ensureServicesGroup(),
      hostNodeId: hostNodeId,
    );
  });

  /// Hosts an active element on an active good.
  Future<void> hostAnalysisItem(String elementId, String hostNodeId) =>
      _run(() async {
        final element = await _requireAnalysisNode(elementId);
        if (InventoryEngine._nodeType(element) != NodeType.item) {
          throw const InventoryException(InventoryErrorCode.requiresItem);
        }
        await _requireHost(hostNodeId);
        await _writeNode(
          elementId,
          NodesCompanion(
            parentId: const Value(PermanentRoots.analysisId),
            hostNodeId: Value(hostNodeId),
          ),
        );
        await _confirmBranch(hostNodeId);
      });

  /// Moves [nodeId] from Analyse to [destinationId] (V5-REF-06-C1 §3.3,
  /// V5-REF-07 §2.4). A good follows the Biens rules (`moveNode`): only an
  /// admissible member moves, and only under a Biens location or container.
  /// An element moves under a grouping or the Analyse root, or is hosted on
  /// a visible good. A grouping stays in the own structure. Anything else is
  /// refused without writing.
  Future<void> moveFromAnalysis(String nodeId, String destinationId) =>
      _run(() async {
        if (nodeId == destinationId) {
          throw const InventoryException(InventoryErrorCode.cycleDetected);
        }
        final node = await _requireNode(nodeId);
        _requireActive(node);
        final destination = await _requireNode(destinationId);
        _requireActive(destination);
        final space = InventorySpace.parse(node.space);
        final destSpace = InventorySpace.parse(destination.space);
        final destType = InventoryEngine._nodeType(destination);

        if (space == InventorySpace.goods) {
          if (!_isAcquisitionSubjectRow(node) ||
              InventoryEngine._nodeType(node) == NodeType.location) {
            throw const InventoryException(InventoryErrorCode.spaceMismatch);
          }
          final projection = AnalysisProjection(
            await _readAnalysisSnapshot(),
            goodsRootId: PermanentRoots.goodsId,
            analysisRootId: PermanentRoots.analysisId,
          );
          if (!projection.isMember(nodeId)) {
            throw const InventoryException(InventoryErrorCode.spaceMismatch);
          }
          if (destSpace != InventorySpace.goods || !destType.canContain) {
            throw const InventoryException(InventoryErrorCode.spaceMismatch);
          }
          await _writeMove(nodeId, destinationId);
          final order = await _nextSiblingOrder(
            inventoryId: node.inventoryId,
            space: InventorySpace.goods,
            parentId: destinationId,
            excludingId: nodeId,
          );
          await _writeNode(nodeId, NodesCompanion(siblingOrder: Value(order)));
          return;
        }

        if (space != InventorySpace.analysis ||
            PermanentRoots.isPermanentId(nodeId)) {
          throw const InventoryException(InventoryErrorCode.spaceMismatch);
        }
        final type = InventoryEngine._nodeType(node);
        if (type == NodeType.item &&
            destSpace == InventorySpace.goods &&
            destType.isItem) {
          await _requireHost(destinationId);
          final projection = AnalysisProjection(
            await _readAnalysisSnapshot(),
            goodsRootId: PermanentRoots.goodsId,
            analysisRootId: PermanentRoots.analysisId,
          );
          if (!projection.isVisible(destinationId)) {
            throw const InventoryException(
              InventoryErrorCode.invalidAnalysisHost,
            );
          }
          await _writeNode(
            nodeId,
            NodesCompanion(
              parentId: const Value(PermanentRoots.analysisId),
              hostNodeId: Value(destinationId),
            ),
          );
          await _confirmBranch(destinationId);
          return;
        }
        if (destSpace != InventorySpace.analysis || !destType.canContain) {
          throw const InventoryException(InventoryErrorCode.spaceMismatch);
        }
        if (node.hostNodeId != null) {
          await _writeNode(
            nodeId,
            const NodesCompanion(hostNodeId: Value(null)),
          );
        }
        await _writeMove(nodeId, destinationId);
      });

  /// New sibling order of the Analyse nodes shown under [displayParentId].
  /// [orderedIds] must be exactly those nodes. Goods keep their Biens order.
  Future<void> reorderAnalysisDisplay({
    required String displayParentId,
    required List<String> orderedIds,
  }) => _run(() async {
    final snapshot = await _readAnalysisSnapshot();
    final projection = AnalysisProjection(
      snapshot,
      goodsRootId: PermanentRoots.goodsId,
      analysisRootId: PermanentRoots.analysisId,
    );
    final current = [
      for (final id in projection.childrenOf(displayParentId))
        if (snapshot.nodes[id]?.space == AnalysisNodeSpace.analysis) id,
    ];
    if (orderedIds.length != current.length ||
        orderedIds.toSet().length != orderedIds.length ||
        !orderedIds.every(current.contains)) {
      throw const InventoryException(InventoryErrorCode.invalidHierarchy);
    }
    for (var i = 0; i < orderedIds.length; i++) {
      await _writeNode(
        orderedIds[i],
        NodesCompanion(siblingOrder: Value(i)),
      );
    }
  });

  /// Whether [nodeId] is an admissible member: its own acquisitions, not a
  /// host or a structural ancestor. Writes nothing.
  Future<bool> nodeHasAcquisitionInfo(String nodeId) => _run(() async {
    final projection = AnalysisProjection(
      await _readAnalysisSnapshot(),
      goodsRootId: PermanentRoots.goodsId,
      analysisRootId: PermanentRoots.analysisId,
    );
    return projection.isMember(nodeId);
  });

  /// Moves an Analyse node in the own structure; a hosted element stops
  /// being hosted. Null destination: the Analyse root.
  Future<void> moveAnalysisNode(String nodeId, String? newParentId) =>
      _run(() async {
        final node = await _requireAnalysisNode(nodeId);
        if (node.hostNodeId != null) {
          await _writeNode(nodeId, const NodesCompanion(hostNodeId: Value(null)));
        }
        await _writeMove(nodeId, newParentId);
      });

  /// Ends an element (withdrawn / `ended`). Its acquisitions stay and move
  /// to history by computation. Refused while it has children.
  Future<void> endAnalysisItem(String elementId) => _run(() async {
    final element = await _requireAnalysisNode(elementId);
    if (InventoryEngine._nodeType(element) != NodeType.item) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    await _requireNoChildren(element);
    await _writeNode(
      elementId,
      NodesCompanion(
        status: Value(NodeStatus.withdrawn.storageValue),
        withdrawalReason: const Value(_endedReason),
        withdrawnAt: Value(_timestamp()),
        parentId: const Value(null),
        hostNodeId: const Value(null),
      ),
    );
  });

  // --- Internals shared with the engine ------------------------------------

  static const _endedReason = 'ended';

  /// Places the active elements hosted on [goodId] in « Services », in the
  /// running transaction (I4).
  Future<void> _rehostToServices(String goodId) async {
    final hosted = await (_db.select(
      _db.nodes,
    )..where((n) => n.hostNodeId.equals(goodId))).get();
    if (hosted.isEmpty) return;
    final services = await _ensureServicesGroup();
    final inventoryId = hosted.first.inventoryId;
    var order = await _nextSiblingOrder(
      inventoryId: inventoryId,
      space: InventorySpace.analysis,
      parentId: services,
    );
    for (final element in hosted) {
      await _writeNode(
        element.id,
        NodesCompanion(
          parentId: Value(services),
          hostNodeId: const Value(null),
          siblingOrder: Value(order++),
        ),
        confirms: false,
      );
    }
    _structureChanges.add(InventorySpace.analysis);
  }

  /// Removes what an error deletion of [nodeId] leaves behind in Analyse:
  /// its lines, the acquisitions left without any line, and their links.
  /// Documents stay (I7).
  Future<void> _releaseAcquisitionsOf(String nodeId) async {
    final lines = await (_db.select(
      _db.acquisitionLines,
    )..where((l) => l.subjectNodeId.equals(nodeId))).get();
    final touched = {for (final l in lines) l.acquisitionId};
    await (_db.delete(
      _db.acquisitionLines,
    )..where((l) => l.subjectNodeId.equals(nodeId))).go();
    for (final acquisitionId in touched) {
      final remaining =
          await (_db.select(_db.acquisitionLines)
                ..where((l) => l.acquisitionId.equals(acquisitionId))
                ..limit(1))
              .getSingleOrNull();
      if (remaining == null) await _deleteAcquisitionRow(acquisitionId);
    }
  }

  /// S-12: before an active need is deleted (its events cascade), its
  /// acquire events become acquisitions, in the same transaction.
  Future<void> _repriseNeedBeforeDeletion(String needId) async {
    final event =
        await (_db.select(_db.purchaseEvents)
              ..where(
                (e) =>
                    e.needNodeId.equals(needId) &
                    e.eventType.equals(PurchaseEventType.acquire.storageValue),
              )
              ..limit(1))
            .getSingleOrNull();
    if (event == null) return;
    await _reprise(onlyNeedId: needId);
  }

  /// Acquisition of a purchase made from À acheter towards Biens, in
  /// [acquireNeed]'s transaction (V5-REF-07 §5.1). The paid price is stored
  /// as given, unit or total, never derived (S-13). Its source is recorded
  /// as processed so that the reprise never recreates it (S-48).
  Future<void> _insertPurchaseAcquisition({
    required String inventoryId,
    required String eventId,
    required String goodId,
    required int quantity,
    required int? paidPriceCents,
    required PaidPriceScope? scope,
    required String createdAt,
  }) async {
    final id = _generateId();
    await _db
        .into(_db.acquisitions)
        .insert(
          AcquisitionsCompanion.insert(
            id: id,
            inventoryId: inventoryId,
            acquiredOn: Value(localDateOf(createdAt)),
            currency: const Value('CAD'),
            amountScale: const Value(_defaultAmountScale),
            origin: AcquisitionOrigin.toBuy.storageValue,
            sourceRef: Value(eventId),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
    await _db
        .into(_db.acquisitionLines)
        .insert(
          AcquisitionLinesCompanion.insert(
            id: _generateId(),
            inventoryId: inventoryId,
            acquisitionId: id,
            subjectNodeId: Value(goodId),
            quantityValue: Value(quantity),
            quantityScale: const Value(0),
            unitAmount: Value(scope == PaidPriceScope.unit ? paidPriceCents : null),
            lineAmount: Value(
              scope == PaidPriceScope.total ? paidPriceCents : null,
            ),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
    final raw = await _readPreference(repriseJournalKey);
    final journal = <String, Object?>{
      'version': 1,
      ...?(raw == null ? null : _decodeObject(raw)),
    };
    final processed = <String>{
      for (final key in (journal['processed'] as List?) ?? const [])
        if (key is String) key,
      repriseSourceKey(AcquisitionOrigin.toBuy, eventId),
    };
    journal['processed'] = processed.toList()..sort();
    await _db
        .into(_db.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(
            key: repriseJournalKey,
            value: jsonEncode(journal),
          ),
        );
  }

  Future<void> _deleteAcquisitionRow(String acquisitionId) async {
    await (_db.delete(
      _db.documentLinks,
    )..where((l) => l.acquisitionId.equals(acquisitionId))).go();
    await (_db.delete(
      _db.acquisitions,
    )..where((a) => a.id.equals(acquisitionId))).go();
  }

  Future<String> _ensureServicesGroup() async {
    final existing = await _findNode(servicesGroupId);
    if (existing != null && existing.status == NodeStatus.active.storageValue) {
      return existing.id;
    }
    final root = await _ensurePermanentRoot(InventorySpace.analysis);
    if (existing != null) {
      throw const InventoryException(InventoryErrorCode.invalidStoredData);
    }
    final inventoryId = await _requireInventoryId();
    final now = _timestamp();
    await _db
        .into(_db.nodes)
        .insert(
          NodesCompanion.insert(
            id: servicesGroupId,
            inventoryId: inventoryId,
            parentId: Value(root.id),
            space: Value(InventorySpace.analysis.storageValue),
            name: servicesGroupName,
            nodeType: NodeType.location.storageValue,
            quantity: const Value(null),
            valueMode: const Value(null),
            financialValueCents: const Value(null),
            siblingOrder: Value(
              await _nextSiblingOrder(
                inventoryId: inventoryId,
                space: InventorySpace.analysis,
                parentId: root.id,
              ),
            ),
            createdAt: now,
            updatedAt: now,
          ),
        );
    // Proposed, not adopted: unconfirmed until the user acts on it (ENV-06).
    if (await _isConfirmationTracked()) {
      _unconfirmed.add(servicesGroupId);
      await _writeUnconfirmed();
    }
    _structureChanges.add(InventorySpace.analysis);
    return servicesGroupId;
  }

  Future<String> _insertAnalysisNode({
    required String name,
    required NodeType type,
    required String parentId,
    required String? hostNodeId,
  }) async {
    final inventoryId = await _requireInventoryId();
    final normalizedName = InventoryName.normalizeForStorage(name);
    await _requireValidParent(
      parentId,
      inventoryId,
      childSpace: InventorySpace.analysis,
    );
    final id = _generateId();
    final now = _timestamp();
    await _db
        .into(_db.nodes)
        .insert(
          NodesCompanion.insert(
            id: id,
            inventoryId: inventoryId,
            parentId: Value(parentId),
            space: Value(InventorySpace.analysis.storageValue),
            name: normalizedName,
            nodeType: type.storageValue,
            quantity: const Value(null),
            valueMode: const Value(null),
            financialValueCents: const Value(null),
            hostNodeId: Value(hostNodeId),
            siblingOrder: Value(
              await _nextSiblingOrder(
                inventoryId: inventoryId,
                space: InventorySpace.analysis,
                parentId: parentId,
              ),
            ),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _confirmBranch(parentId);
    if (hostNodeId != null) await _confirmBranch(hostNodeId);
    return id;
  }

  Future<Node> _requireAnalysisNode(String nodeId) async {
    final node = await _requireNode(nodeId);
    _requireActive(node);
    if (InventorySpace.parse(node.space) != InventorySpace.analysis ||
        PermanentRoots.isPermanentId(nodeId)) {
      throw const InventoryException(InventoryErrorCode.spaceMismatch);
    }
    return node;
  }

  Future<void> _requireHost(String hostNodeId) async {
    final host = await _findNode(hostNodeId);
    if (host == null ||
        host.status != NodeStatus.active.storageValue ||
        InventorySpace.parse(host.space) != InventorySpace.goods ||
        !InventoryEngine._nodeType(host).isItem) {
      throw const InventoryException(InventoryErrorCode.invalidAnalysisHost);
    }
  }

  bool _isAcquisitionSubjectRow(Node node) {
    final space = InventorySpace.parse(node.space);
    if (space == InventorySpace.goods) return InventoryEngine._nodeType(node).isItem;
    return space == InventorySpace.analysis &&
        InventoryEngine._nodeType(node) == NodeType.item;
  }

  Future<AcquisitionRow> _requireAcquisition(String id) async {
    final row = await (_db.select(
      _db.acquisitions,
    )..where((a) => a.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw const InventoryException(InventoryErrorCode.acquisitionNotFound);
    }
    return row;
  }

  Future<DocumentRow> _requireDocument(String id) async {
    final row = await (_db.select(
      _db.documents,
    )..where((d) => d.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw const InventoryException(InventoryErrorCode.documentNotFound);
    }
    return row;
  }

  Future<void> _confirmSubjects(List<_EncodedLine> lines) async {
    for (final line in lines) {
      final subject = line.subjectNodeId;
      if (subject != null) await _confirmBranch(subject);
    }
  }

  Future<void> _insertLine(
    String inventoryId,
    String acquisitionId,
    _EncodedLine line,
    int index,
    String now,
  ) => _db
      .into(_db.acquisitionLines)
      .insert(
        AcquisitionLinesCompanion.insert(
          id: _generateId(),
          inventoryId: inventoryId,
          acquisitionId: acquisitionId,
          subjectNodeId: Value(line.subjectNodeId),
          description: Value(line.description),
          reference: Value(line.reference),
          quantityValue: Value(line.quantityValue),
          quantityScale: Value(line.quantityScale),
          quantityUnit: Value(line.quantityUnit),
          unitAmount: Value(line.unitAmount),
          lineAmount: Value(line.lineAmount),
          lineTax: Value(line.lineTax),
          sortIndex: Value(index),
          createdAt: now,
          updatedAt: now,
        ),
      );

  Future<void> _insertFieldState({
    required String inventoryId,
    required String acquisitionId,
    required String? lineId,
    required String field,
    required FieldStateKind state,
    required AcquisitionOrigin provenance,
    required Map<String, Object?>? detail,
  }) => _db
      .into(_db.acquisitionFieldStates)
      .insert(
        AcquisitionFieldStatesCompanion.insert(
          id: _generateId(),
          inventoryId: inventoryId,
          acquisitionId: acquisitionId,
          lineId: Value(lineId),
          field: field,
          state: state.storageValue,
          provenance: provenance.storageValue,
          detail: Value(detail == null ? null : jsonEncode(detail)),
        ),
      );

  /// Validates a draft and encodes its amounts at one scale: the largest
  /// needed, at least 2, at most 6. Nothing is rounded. A kept line may keep
  /// a subject that has since been withdrawn or ended (history).
  Future<_EncodedDraft> _encodeDraft(
    AcquisitionDraft draft, {
    Map<String, AcquisitionLineRow> keptSubjects = const {},
  }) async {
    final currency = draft.currency.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
      throw const InventoryException(InventoryErrorCode.invalidAcquisitionData);
    }
    final date = draft.acquiredOn;
    if (date != null && validLocalDate(date) == null) {
      throw const InventoryException(InventoryErrorCode.invalidAcquisitionData);
    }
    final amounts = <DecimalAmount?>[
      draft.subtotal,
      draft.tax,
      draft.fees,
      draft.total,
      for (final l in draft.lines) ...[l.unitAmount, l.lineAmount, l.lineTax],
    ];
    var scale = _defaultAmountScale;
    for (final a in amounts) {
      if (a == null) continue;
      final s = a.normalized().scale;
      if (s > scale) scale = s;
    }
    if (scale > _maxScale) {
      throw const InventoryException(InventoryErrorCode.invalidAcquisitionData);
    }
    int? encode(DecimalAmount? amount) {
      if (amount == null) return null;
      final units = amount.toIntAtScale(scale);
      if (units == null) {
        throw const InventoryException(
          InventoryErrorCode.invalidAcquisitionData,
        );
      }
      return units;
    }

    final lines = <_EncodedLine>[];
    for (final l in draft.lines) {
      final subject = l.subjectNodeId;
      final unchanged =
          subject != null &&
          keptSubjects[l.existingLineId]?.subjectNodeId == subject;
      if (subject != null && !unchanged) {
        final node = await _findNode(subject);
        if (node == null ||
            node.status != NodeStatus.active.storageValue ||
            !_isAcquisitionSubjectRow(node)) {
          throw const InventoryException(
            InventoryErrorCode.invalidAcquisitionSubject,
          );
        }
      }
      int? quantityValue;
      int? quantityScale;
      final quantity = l.quantity;
      if (quantity != null) {
        final normalized = quantity.normalized();
        if (normalized.compareTo(DecimalAmount.zero) <= 0 ||
            normalized.scale > _maxScale) {
          throw const InventoryException(
            InventoryErrorCode.invalidAcquisitionData,
          );
        }
        quantityScale = normalized.scale;
        quantityValue = normalized.toIntAtScale(quantityScale);
        if (quantityValue == null) {
          throw const InventoryException(
            InventoryErrorCode.invalidAcquisitionData,
          );
        }
      }
      final unit = InventoryEngine._normalizeOptional(l.quantityUnit);
      if (unit != null && quantity == null) {
        throw const InventoryException(
          InventoryErrorCode.invalidAcquisitionData,
        );
      }
      lines.add(
        _EncodedLine(
          existingLineId: l.existingLineId,
          subjectNodeId: subject,
          description: InventoryEngine._normalizeOptional(l.description),
          reference: InventoryEngine._normalizeOptional(l.reference),
          quantityValue: quantityValue,
          quantityScale: quantityScale,
          quantityUnit: unit,
          unitAmount: encode(l.unitAmount),
          lineAmount: encode(l.lineAmount),
          lineTax: encode(l.lineTax),
        ),
      );
    }
    return _EncodedDraft(
      acquiredOn: date,
      supplier: InventoryEngine._normalizeOptional(draft.supplier),
      reference: InventoryEngine._normalizeOptional(draft.reference),
      currency: currency,
      scale: scale,
      subtotal: encode(draft.subtotal),
      tax: encode(draft.tax),
      fees: encode(draft.fees),
      total: encode(draft.total),
      lines: lines,
    );
  }

  Future<AnalysisSnapshot> _readAnalysisSnapshot() async =>
      (await _readAnalysisSources()).$1;

  Future<(AnalysisSnapshot, List<Node>)> _readAnalysisSources() async {
    final inventoryId = await _requireInventoryId();
    final nodes = await (_db.select(
      _db.nodes,
    )..where((n) => n.inventoryId.equals(inventoryId))).get();
    final acquisitions = await (_db.select(
      _db.acquisitions,
    )..where((a) => a.inventoryId.equals(inventoryId))).get();
    final lines = await (_db.select(
      _db.acquisitionLines,
    )..where((l) => l.inventoryId.equals(inventoryId))).get();
    final states = await (_db.select(
      _db.acquisitionFieldStates,
    )..where((s) => s.inventoryId.equals(inventoryId))).get();
    final documents = await (_db.select(
      _db.documents,
    )..where((d) => d.inventoryId.equals(inventoryId))).get();
    final links = await (_db.select(
      _db.documentLinks,
    )..where((l) => l.inventoryId.equals(inventoryId))).get();
    try {
      final snapshot = AnalysisSnapshot(
        nodes: [
          for (final n in nodes)
            AnalysisNodeRecord(
              id: n.id,
              space: switch (InventorySpace.parse(n.space)) {
                InventorySpace.goods => AnalysisNodeSpace.goods,
                InventorySpace.stock => AnalysisNodeSpace.stock,
                InventorySpace.toBuy => AnalysisNodeSpace.toBuy,
                InventorySpace.analysis => AnalysisNodeSpace.analysis,
              },
              isLocation: n.nodeType == NodeType.location.storageValue,
              canContain: InventoryEngine._nodeType(n).canContain,
              parentId: n.parentId,
              hostNodeId: n.hostNodeId,
              isActive: n.status == NodeStatus.active.storageValue,
              withdrawnAt: n.withdrawnAt == null
                  ? null
                  : DateTime.tryParse(n.withdrawnAt!),
              ended: n.withdrawalReason == _endedReason,
            ),
        ],
        acquisitions: [
          for (final a in acquisitions)
            AcquisitionRecord(
              id: a.id,
              acquiredOn: a.acquiredOn,
              supplier: a.supplier,
              reference: a.reference,
              currency: a.currency,
              amountScale: a.amountScale,
              subtotal: a.subtotalAmount,
              tax: a.taxAmount,
              fees: a.feesAmount,
              total: a.totalAmount,
              origin: AcquisitionOrigin.parse(a.origin),
              sourceRef: a.sourceRef,
              reviewState: ReviewState.parse(a.reviewState),
              duplicateOfId: a.duplicateOfId,
            ),
        ],
        lines: [
          for (final l in lines)
            AcquisitionLineRecord(
              id: l.id,
              acquisitionId: l.acquisitionId,
              subjectNodeId: l.subjectNodeId,
              description: l.description,
              reference: l.reference,
              quantityValue: l.quantityValue,
              quantityScale: l.quantityScale,
              quantityUnit: l.quantityUnit,
              unitAmount: l.unitAmount,
              lineAmount: l.lineAmount,
              lineTax: l.lineTax,
              sortIndex: l.sortIndex,
            ),
        ],
        fieldStates: [
          for (final s in states)
            FieldStateRecord(
              acquisitionId: s.acquisitionId,
              lineId: s.lineId,
              field: s.field,
              state: FieldStateKind.parse(s.state),
              provenance: AcquisitionOrigin.parse(s.provenance),
              detail: _decodeObject(s.detail),
            ),
        ],
        documents: [
          for (final d in documents)
            DocumentRecord(
              id: d.id,
              relPath: d.relPath,
              qualification: DocumentQualification.parse(d.qualification),
              contentSha256: d.contentSha256,
              displayName: d.displayName,
              mimeType: d.mimeType,
              byteSize: d.byteSize,
            ),
        ],
        links: [
          for (final l in links)
            DocumentLinkRecord(
              id: l.id,
              documentId: l.documentId,
              nodeId: l.nodeId,
              acquisitionId: l.acquisitionId,
            ),
        ],
      );
      return (snapshot, nodes);
    } on StateError catch (error) {
      throw InventoryException(InventoryErrorCode.invalidStoredData, cause: error);
    }
  }

  static Map<String, Object?>? _decodeObject(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}

class _EncodedLine {
  const _EncodedLine({
    required this.existingLineId,
    required this.subjectNodeId,
    required this.description,
    required this.reference,
    required this.quantityValue,
    required this.quantityScale,
    required this.quantityUnit,
    required this.unitAmount,
    required this.lineAmount,
    required this.lineTax,
  });

  final String? existingLineId;
  final String? subjectNodeId;
  final String? description;
  final String? reference;
  final int? quantityValue;
  final int? quantityScale;
  final String? quantityUnit;
  final int? unitAmount;
  final int? lineAmount;
  final int? lineTax;
}

class _EncodedDraft {
  const _EncodedDraft({
    required this.acquiredOn,
    required this.supplier,
    required this.reference,
    required this.currency,
    required this.scale,
    required this.subtotal,
    required this.tax,
    required this.fees,
    required this.total,
    required this.lines,
  });

  final String? acquiredOn;
  final String? supplier;
  final String? reference;
  final String currency;
  final int scale;
  final int? subtotal;
  final int? tax;
  final int? fees;
  final int? total;
  final List<_EncodedLine> lines;
}
