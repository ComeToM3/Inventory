import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/help_screen.dart';

void main() {
  testWidgets('aide : cinq espaces, sans mention de qualification', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HelpScreen()));

    expect(find.text(AppStrings.helpTitle), findsOneWidget);
    expect(find.textContaining('émulateur'), findsNothing);
    expect(find.text(AppStrings.helpSpacesBody), findsOneWidget);
    expect(find.textContaining('Biens'), findsWidgets);
    expect(find.textContaining('Stock'), findsWidgets);
    expect(find.textContaining('À acheter'), findsWidgets);
    expect(find.textContaining('Actions'), findsWidgets);
    expect(find.textContaining('Analyse'), findsWidgets);
    expect(find.textContaining('interprétation'), findsNothing);
    expect(find.textContaining('Windows'), findsNothing);

    await tester.scrollUntilVisible(
      find.text(AppStrings.helpBackupBody),
      300,
    );
    expect(find.text(AppStrings.helpBackupBody), findsOneWidget);
    expect(find.text(AppStrings.helpProfilesBody), findsOneWidget);
  });
}
