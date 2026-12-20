import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/app_theme.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/inventory_dialog.dart';
import 'package:inventory/core/domain/inventory_models.dart';

/// MSG-02 — dialogues compacts, commande principale à mi-hauteur de l'écran,
/// voile et rôle destructif selon l'harmonie.
void main() {
  Future<BuildContext> pumpHost(
    WidgetTester tester, {
    ChromaticHarmonyId harmony = AppearanceDefaults.harmony,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late BuildContext host;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.forHarmony(
          ResolvedAppearanceColors.resolve(harmonyId: harmony),
        ),
        home: Builder(
          builder: (context) {
            host = context;
            return const Scaffold(body: SizedBox.expand());
          },
        ),
      ),
    );
    return host;
  }

  double primaryCenterY(WidgetTester tester) =>
      tester.getCenter(find.byType(FilledButton)).dy;

  testWidgets('court ou long : commande principale au milieu de l’écran', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    final screenMiddle =
        tester.view.physicalSize.height / tester.view.devicePixelRatio / 2;

    for (final message in [
      'Court.',
      List.filled(12, 'Ligne de texte.').join('\n'),
    ]) {
      final result = confirmInventoryAction(
        context,
        title: 'Titre',
        message: message,
        confirmLabel: 'Valider',
      );
      await tester.pumpAndSettle();
      expect(
        primaryCenterY(tester),
        moreOrLessEquals(screenMiddle, epsilon: 1),
      );
      await tester.tap(find.text(AppStrings.cancel));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    }
  });

  testWidgets('contenu plus haut que l’écran : dialogue borné, défilant', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    final result = confirmInventoryAction(
      context,
      title: 'Titre',
      message: List.filled(200, 'Ligne de texte.').join('\n'),
      confirmLabel: 'Valider',
    );
    await tester.pumpAndSettle();
    final dialog = tester.getRect(find.byType(InventoryDialog));
    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(dialog.top, greaterThanOrEqualTo(InventoryDialog.screenMargin));
    expect(
      dialog.bottom,
      lessThanOrEqualTo(height - InventoryDialog.screenMargin),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('destructif : rôle erreur ; voile teinté par l’harmonie', (
    tester,
  ) async {
    final context = await pumpHost(tester, harmony: ChromaticHarmonyId.nocturne);
    unawaited(
      confirmInventoryAction(
        context,
        title: 'Supprimer',
        message: 'Définitif.',
        confirmLabel: AppStrings.delete,
        destructive: true,
      ),
    );
    await tester.pumpAndSettle();
    final scheme = Theme.of(context).colorScheme;
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.style!.backgroundColor!.resolve({}), scheme.error);
    final barrier = tester
        .widgetList<ModalBarrier>(find.byType(ModalBarrier))
        .last;
    expect(barrier.color, InventoryColors.scrim);
    expect(
      InventoryColors.scrim.withValues(alpha: 1),
      InventoryColors.petroleumDark,
    );
  });

  testWidgets('suppression simple : 1 confirmation, couleur de l’harmonie',
      (tester) async {
    final context = await pumpHost(tester);
    final result = confirmInventoryDeletion(
      context,
      title: AppStrings.confirmDelete,
      message: AppStrings.deleteConfirmation,
      hasUserDetails: false,
    );
    await tester.pumpAndSettle();
    final scheme = Theme.of(context).colorScheme;
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.style!.backgroundColor?.resolve({}), isNot(scheme.error));
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    expect(find.byType(InventoryDialog), findsNothing);
    expect(await result, isTrue);
  });

  testWidgets('suppression fiche renseignée : 2 confirmations explicites',
      (tester) async {
    final context = await pumpHost(tester);

    // Annulation à la seconde confirmation -> false.
    final cancelled = confirmInventoryDeletion(
      context,
      title: AppStrings.confirmDelete,
      message: AppStrings.deleteConfirmation,
      hasUserDetails: true,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.confirmDeleteFilledSheetTitle), findsOneWidget);
    expect(find.text(AppStrings.deleteFilledSheetConfirmation), findsOneWidget);
    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    expect(await cancelled, isFalse);

    // Validation des deux confirmations -> true.
    final confirmed = confirmInventoryDeletion(
      context,
      title: AppStrings.confirmDelete,
      message: AppStrings.deleteConfirmation,
      hasUserDetails: true,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.confirmDeleteAction));
    await tester.pumpAndSettle();
    expect(await confirmed, isTrue);
  });

  test('hasUserSheetDetails distingue défauts / structures proposées et fiche renseignée',
      () {
    final now = DateTime.utc(2026, 12, 19);
    InventoryNode makeNode({
      InventorySpace space = InventorySpace.goods,
      NodeType type = NodeType.item,
      String? condition,
      int? quantity = 1,
      NodeValuation? valuation,
      int? stockReference,
      int? desiredQuantity,
      int? targetPriceCents,
      String? iconKey,
      String? photoRelPath,
      ItemObjective objective = ItemObjective.none,
      bool awaitingConfirmation = false,
    }) =>
        InventoryNode(
          id: 'n1',
          parentId: 'root',
          space: space,
          name: 'Cuisine',
          type: type,
          condition: condition,
          quantity: quantity,
          valuation: valuation,
          stockReference: stockReference,
          desiredQuantity: desiredQuantity,
          targetPriceCents: targetPriceCents,
          iconKey: iconKey,
          photoRelPath: photoRelPath,
          objective: objective,
          status: NodeStatus.active,
          withdrawalReason: null,
          withdrawnAt: null,
          createdAt: now,
          updatedAt: now,
          awaitingConfirmation: awaitingConfirmation,
        );

    // Structure proposée par défaut ou création rapide sans complément -> false.
    expect(
      makeNode(type: NodeType.location, quantity: null, awaitingConfirmation: true)
          .hasUserSheetDetails,
      isFalse,
    );
    expect(
      makeNode(type: NodeType.itemContainer, quantity: 1, awaitingConfirmation: true)
          .hasUserSheetDetails,
      isFalse,
    );
    expect(makeNode().hasUserSheetDetails, isFalse);
    expect(
      makeNode(space: InventorySpace.stock, quantity: 4).hasUserSheetDetails,
      isFalse,
    );
    expect(
      makeNode(space: InventorySpace.toBuy, quantity: 1, desiredQuantity: 1)
          .hasUserSheetDetails,
      isFalse,
    );

    // Informations renseignées -> true.
    expect(makeNode(condition: 'Bon état').hasUserSheetDetails, isTrue);
    expect(makeNode(valuation: const FinancialValuation(0)).hasUserSheetDetails, isTrue);
    expect(makeNode(valuation: const SentimentalValuation(3)).hasUserSheetDetails, isTrue);
    expect(makeNode(iconKey: 'kitchen').hasUserSheetDetails, isTrue);
    expect(makeNode(photoRelPath: 'photos/a.webp').hasUserSheetDetails, isTrue);
    expect(makeNode(objective: ItemObjective.sell).hasUserSheetDetails, isTrue);
    expect(makeNode(quantity: 2).hasUserSheetDetails, isTrue);
    expect(
      makeNode(space: InventorySpace.stock, quantity: 4, stockReference: 10)
          .hasUserSheetDetails,
      isTrue,
    );
    expect(
      makeNode(space: InventorySpace.toBuy, quantity: 1, targetPriceCents: 500)
          .hasUserSheetDetails,
      isTrue,
    );
  });
}
