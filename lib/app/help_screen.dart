import 'package:flutter/material.dart';

import 'app_strings.dart';

/// In-app help. Progressive, no onboarding, no network.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.helpTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Text(AppStrings.helpIntro, style: textTheme.bodyMedium),
            const SizedBox(height: 20),
            const _HelpSection(
              title: AppStrings.helpSpacesTitle,
              body: AppStrings.helpSpacesBody,
            ),
            const _HelpSection(
              title: AppStrings.helpTreeTitle,
              body: AppStrings.helpTreeBody,
            ),
            const _HelpSection(
              title: AppStrings.helpGoodsTitle,
              body: AppStrings.helpGoodsBody,
            ),
            const _HelpSection(
              title: AppStrings.helpStockTitle,
              body: AppStrings.helpStockBody,
            ),
            const _HelpSection(
              title: AppStrings.helpBuyTitle,
              body: AppStrings.helpBuyBody,
            ),
            const _HelpSection(
              title: AppStrings.helpActionsTitle,
              body: AppStrings.helpActionsBody,
            ),
            const _HelpSection(
              title: AppStrings.helpAnalysisTitle,
              body: AppStrings.helpAnalysisBody,
            ),
            const _HelpSection(
              title: AppStrings.helpHistoryTitle,
              body: AppStrings.helpHistoryBody,
            ),
            const _HelpSection(
              title: AppStrings.helpProfilesTitle,
              body: AppStrings.helpProfilesBody,
            ),
            const _HelpSection(
              title: AppStrings.helpBackupTitle,
              body: AppStrings.helpBackupBody,
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpSection extends StatelessWidget {
  const _HelpSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
