import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/action_notes.dart';

void main() {
  group('ActionNotes', () {
    test('parse empty / blank', () {
      expect(ActionNotes.parse(null), isEmpty);
      expect(ActionNotes.parse(''), isEmpty);
      expect(ActionNotes.parse('  \n  '), isEmpty);
    });

    test('parse preserves legacy single block as one point', () {
      expect(
        ActionNotes.parse('Disque externe dans le tiroir du bureau.'),
        ['Disque externe dans le tiroir du bureau.'],
      );
    });

    test('parse splits newlines and strips bullets', () {
      expect(
        ActionNotes.parse(
          '• AEC débute le 11 janvier.\n'
          '- Travailler 4 à 5 jours\n'
          '* Pas de temps supplémentaire.\n'
          '· En parler à José.\n',
        ),
        [
          'AEC débute le 11 janvier.',
          'Travailler 4 à 5 jours',
          'Pas de temps supplémentaire.',
          'En parler à José.',
        ],
      );
    });

    test('serialize drops blanks and joins with newlines', () {
      expect(
        ActionNotes.serialize([
          '  Premier  ',
          '',
          'Deuxième',
          '   ',
        ]),
        'Premier\nDeuxième',
      );
      expect(ActionNotes.serialize(const []), isNull);
      expect(ActionNotes.serialize(['  ']), isNull);
    });

    test('round-trip keeps order', () {
      const points = [
        'AEC débute le 11 janvier.',
        'Travailler 4 à 5 jours par semaine.',
        'Pas de temps supplémentaire.',
        'En parler à José.',
      ];
      final stored = ActionNotes.serialize(points);
      expect(ActionNotes.parse(stored), points);
    });

    test('serialize respects soft ceiling without inventing content', () {
      final long = 'x' * 2500;
      final stored = ActionNotes.serialize([long])!;
      expect(stored.length, ActionNotes.maxStoredLength);
      expect(stored, long.substring(0, ActionNotes.maxStoredLength));
    });
  });
}
