import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/inventory_bubble.dart';
import 'package:inventory/app/inventory_messages.dart';

void main() {
  var taps = 0;
  late BuildContext screen;

  Future<void> pumpScreen(WidgetTester tester) async {
    taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Biens')),
          body: Builder(
            builder: (context) {
              screen = context;
              return ListView(
                children: [
                  ListTile(
                    key: const Key('first-row'),
                    title: const Text('Cuisine'),
                    onTap: () => taps++,
                  ),
                  for (var i = 0; i < 10; i++) ListTile(title: Text('Ligne $i')),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets('bulle sous l’AppBar, sans déplacer ni bloquer le contenu, '
      'retirée après 3 s', (tester) async {
    await pumpScreen(tester);
    final rowBefore = tester.getRect(find.byKey(const Key('first-row')));

    showInventoryMessage(screen, 'Élément supprimé');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('Élément supprimé'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    final bubble = tester.getRect(find.byType(InventoryBubbleSurface));
    final appBar = tester.getRect(find.byType(AppBar));
    expect(bubble.top, appBar.bottom + InventoryBubbleGeometry.topGap);
    expect(bubble.left, InventoryBubbleGeometry.horizontalInset);
    expect(
      bubble.width,
      appBar.width - 2 * InventoryBubbleGeometry.horizontalInset,
    );
    expect(bubble.height, lessThan(80));
    expect(tester.getRect(find.byKey(const Key('first-row'))), rowBefore);

    await tester.tap(find.byKey(const Key('first-row')), warnIfMissed: false);
    expect(taps, 1);

    await tester.pump(InventoryInfoBubble.visibleDuration);
    await tester.pumpAndSettle();
    expect(find.text('Élément supprimé'), findsNothing);
    expect(find.byType(InventoryBubbleSurface), findsNothing);
  });

  testWidgets('un nouveau message remplace le précédent et relance le délai',
      (tester) async {
    await pumpScreen(tester);

    showInventoryMessage(screen, 'Premier');
    await tester.pump(const Duration(seconds: 2));
    showInventoryMessage(screen, 'Second');
    await tester.pump();

    expect(find.text('Premier'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    expect(find.byType(InventoryBubbleSurface), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Second'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(InventoryBubbleSurface), findsNothing);
  });
}
