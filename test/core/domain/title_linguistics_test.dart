import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/title_linguistics.dart';

void main() {
  setUp(() {
    TitleLinguistics.clearVocabularyForTest();
    TitleLinguistics.seedVocabulary(const [
      'ordinateur',
      'telephone',
      'perceuse',
      'guitare',
      'guitar',
      'randonnee',
      'cable',
      'instantane',
      'chocolat',
      'livre',
      'cafe',
      'sucre',
    ]);
  });

  tearDown(TitleLinguistics.clearVocabularyForTest);

  group('normalize', () {
    test('replie accents et ponctuation', () {
      expect(
        TitleLinguistics.normalize("Café d'instantané — noisette!"),
        'cafe instantane noisette',
      );
    });

    test('retire les élisions apostrophe sans avaler les unités', () {
      expect(
        TitleLinguistics.normalize("L'ordinateur de Jean"),
        'ordinateur de jean',
      );
      expect(
        TitleLinguistics.normalize('Sac de randonnée 45 L'),
        'sac de randonnee 45 l',
      );
    });

    test('préserve chiffres et références découpées', () {
      expect(
        TitleLinguistics.normalize('Câble USB-C 65W'),
        'cable usb c 65w',
      );
    });
  });

  group('morphologie', () {
    test('pluriels FR / EN courants', () {
      expect(TitleLinguistics.singularize('livres'), 'livre');
      expect(TitleLinguistics.singularize('couteaux'), 'couteau');
      expect(TitleLinguistics.singularize('journaux'), 'journal');
      expect(TitleLinguistics.singularize('batteries'), 'battery');
      expect(TitleLinguistics.singularize('souris'), 'souris');
    });
  });

  group('interprétation', () {
    test('abréviation productive ordi', () {
      final i = TitleLinguistics.interpret('ordi portable Dell');
      expect(i.original, 'ordi portable Dell');
      expect(i.matchingTokens, contains('ordinateur'));
      expect(i.expandedNormalized, contains('ordinateur'));
      expect(i.protectedTokens, contains('dell'));
    });

    test('faute unique DL-1 contre lexique domaine', () {
      final i = TitleLinguistics.interpret('percuse sans fil');
      expect(i.matchingTokens, contains('perceuse'));
      expect(i.expandedNormalized.split(' ').first, 'perceuse');
    });

    test('préfixe unique rando → randonnee', () {
      final i = TitleLinguistics.interpret('sac de rando 45 L');
      expect(i.matchingTokens, contains('randonnee'));
    });

    test('ne dénature pas les marques / techniques', () {
      final i = TitleLinguistics.interpret('Perceuse DeWalt DCD791');
      expect(i.protectedTokens.contains('dewalt'), isTrue);
      expect(i.protectedTokens.contains('dcd791'), isTrue);
      expect(i.original, 'Perceuse DeWalt DCD791');
    });

    test('titre original intact dans le résultat', () {
      const raw = 'Cafe insta noisette';
      final i = TitleLinguistics.interpret(raw);
      expect(i.original, raw);
      expect(i.normalized, 'cafe insta noisette');
    });
  });
}
