import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/analysis/acquisition_aggregator.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../tree/tree.dart';
import 'acquisition_consultation.dart';
import 'analysis_format.dart';
import 'analysis_tree_controller.dart';

/// Analyse history (V5-REF-06-C1 §3.7): acquisitions of withdrawn goods and
/// ended elements, those without any element, and cumulative spending.
/// A distinct screen, like the Biens history; an acquisition opens its
/// screen, where it can be corrected or deleted.
class AnalysisHistoryScreen extends StatefulWidget {
  const AnalysisHistoryScreen({super.key, required this.controller});

  final AnalysisTreeController controller;

  @override
  State<AnalysisHistoryScreen> createState() => _AnalysisHistoryScreenState();
}

class _AnalysisHistoryScreenState extends State<AnalysisHistoryScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    if (widget.controller.isStale || widget.controller.view == null) {
      unawaited(widget.controller.reload());
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final view = controller.view;
    if (view == null) {
      if (controller.hasError) {
        return TreeEmptyMessage(
          message: AppStrings.analysisReadError,
          action: TextButton(
            onPressed: () => unawaited(controller.reload()),
            child: const Text(AppStrings.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    final historical = view.historicalBreakdowns;
    final unassigned = view.unassignedBreakdowns;
    final aggregator = view.aggregator;
    final cumulative = aggregator.cumulativeSpending();
    final undated = aggregator.undatedSpending();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (!view.repriseCompleted)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              AppStrings.analysisRepriseIncomplete,
              style: TextStyle(color: InventoryColors.alert),
            ),
          ),
        _TotalsLine(
          AppStrings.analysisCumulativeTotal,
          cumulative.total,
        ),
        if (!undated.total.isEmpty)
          _TotalsLine(AppStrings.analysisUndatedTotal, undated.total),
        _TotalsLine(
          AppStrings.analysisHistoricalTotal,
          aggregator.historicalSpending().total,
        ),
        if (historical.isEmpty && unassigned.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              AppStrings.analysisHistoryEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: InventoryColors.mutedText),
            ),
          ),
        if (historical.isNotEmpty) ...[
          _Title(AppStrings.analysisHistoricalAcquisitions),
          for (final b in historical) _HistoryTile(controller: controller, view: view, breakdown: b),
        ],
        if (unassigned.isNotEmpty) ...[
          _Title(AppStrings.analysisUnassignedAcquisitions),
          for (final b in unassigned) _HistoryTile(controller: controller, view: view, breakdown: b),
        ],
      ],
    );
  }
}

class _TotalsLine extends StatelessWidget {
  const _TotalsLine(this.label, this.totals);

  final String label;
  final CurrencyTotals totals;

  @override
  Widget build(BuildContext context) {
    final text = totals.isEmpty
        ? AppStrings.analysisNoAmount
        : describeAnalysisTotals(totals).join(' ; ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: TextStyle(color: InventoryColors.mutedText),
            ),
            TextSpan(
              text: text,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    );
  }
}

/// Subjects of the acquisition (withdrawn or ended named), then its summary.
class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.controller,
    required this.view,
    required this.breakdown,
  });

  final AnalysisTreeController controller;
  final AnalysisView view;
  final AcquisitionBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final acquisition = breakdown.acquisition;
    final subjects = <String>{
      for (final line
          in view.snapshot.linesByAcquisition[acquisition.id] ?? const [])
        if (line.subjectNodeId case final id?)
          view.names[id] ?? AppStrings.analysisNotProvided,
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        subjects.isEmpty
            ? AppStrings.analysisUnattributed
            : subjects.join(', '),
      ),
      subtitle: Text(analysisAcquisitionSummary(view, acquisition)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => AcquisitionConsultationScreen.open(
        context,
        engine: controller.engine,
        view: view,
        acquisitionId: acquisition.id,
      ),
    );
  }
}
