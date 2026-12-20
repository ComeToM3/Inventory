import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_name.dart';

void main() {
  group('InventoryName.display', () {
    test('capitalisation sélective : mots significatifs en majuscule, mots de '
        'liaison en minuscule (FR / EN / ES)', () {
      expect(InventoryName.display('chambre'), 'Chambre');
      expect(InventoryName.display('chambre principale'), 'Chambre Principale');
      expect(InventoryName.display('salle de bain'), 'Salle de Bain');
      expect(InventoryName.display('Salle de bain'), 'Salle de Bain');
      expect(
        InventoryName.display('maison ou appartement'),
        'Maison ou Appartement',
      );
      expect(InventoryName.display('machine à café'), 'Machine à Café');
      expect(InventoryName.display('boîte en plastique'), 'Boîte en Plastique');
      expect(InventoryName.display('couteau du chef'), 'Couteau du Chef');
      expect(
        InventoryName.display('crème pour les mains'),
        'Crème pour les Mains',
      );
      expect(InventoryName.display('sel et poivre'), 'Sel et Poivre');
      expect(InventoryName.display('iphone 12 mini'), 'Iphone 12 Mini');
      expect(
        InventoryName.display('sac de randonnée North Face'),
        'Sac de Randonnée North Face',
      );
      expect(InventoryName.display('sac de camping'), 'Sac de Camping');
      expect(InventoryName.display('boîte de vis M4'), 'Boîte de Vis M4');
      expect(InventoryName.display('cuchilo de cosina'), 'Cuchilo de Cosina');
      expect(
        InventoryName.display('boite de fishing gear'),
        'Boite de Fishing Gear',
      );
      expect(InventoryName.display('  lampe  de bureau'), '  Lampe  de Bureau');
      // Anglais et espagnol
      expect(InventoryName.display('box of tools'), 'Box of Tools');
      expect(
        InventoryName.display('the bottle of water'),
        'The Bottle of Water',
      );
      expect(
        InventoryName.display('aceite de oliva y sal'),
        'Aceite de Oliva y Sal',
      );
      expect(
        InventoryName.display('cuchillo del chef'),
        'Cuchillo del Chef',
      );
      // Premier mot toujours capitalisé même s'il est un mot de liaison
      expect(InventoryName.display('la cuisine'), 'La Cuisine');
      expect(InventoryName.display('à acheter'), 'À Acheter');
    });

    test('traite les formes élidées (d\', l\', apostrophe courbe)', () {
      expect(InventoryName.display("huile d'olive"), "Huile d'Olive");
      expect(InventoryName.display('huile d’olive'), 'Huile d’Olive');
      expect(InventoryName.display("chambre d'amis"), "Chambre d'Amis");
      expect(InventoryName.display("local d'entretien"), "Local d'Entretien");
      expect(InventoryName.display("à l'abri"), "À l'Abri");
      expect(InventoryName.display("l'atelier"), "L'Atelier");
    });

    test('préserve les mots qui ont déjà une majuscule', () {
      expect(InventoryName.display('iPhone'), 'iPhone');
      expect(InventoryName.display('eBay'), 'eBay');
      expect(InventoryName.display('macOS'), 'macOS');
      expect(InventoryName.display('USB-C'), 'USB-C');
      expect(InventoryName.display('4K'), '4K');
      expect(InventoryName.display('Chambre'), 'Chambre');
      expect(
        InventoryName.display('sac de camping MSR'),
        'Sac de Camping MSR',
      );
      expect(InventoryName.display('cable USB'), 'Cable USB');
      expect(InventoryName.display('boite de vis M4'), 'Boite de Vis M4');
      expect(InventoryName.display('iPhone 12 mini'), 'iPhone 12 Mini');
      expect(InventoryName.display('AMD RX 6600 XT'), 'AMD RX 6600 XT');
      expect(
        InventoryName.display('SSD Samsung 990 PRO'),
        'SSD Samsung 990 PRO',
      );
    });
  });

  group('InventoryName.normalizeForStorage', () {
    test('trim sans réécrire les lettres ni la casse', () {
      expect(
        InventoryName.normalizeForStorage('  sac de camping MSR  '),
        'sac de camping MSR',
      );
      expect(InventoryName.normalizeForStorage('  clavier  '), 'clavier');
    });

    test('conserve un nom historique inchangé même s’il dépasse 80', () {
      final long = 'x' * 90;
      expect(
        InventoryName.normalizeForStorage(long, existingStored: long),
        long,
      );
    });

    test('refuse un nouveau nom trop long', () {
      expect(
        () => InventoryName.normalizeForStorage('y' * 81),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.nameTooLong,
          ),
        ),
      );
    });

    test('refuse un nom vide', () {
      expect(
        () => InventoryName.normalizeForStorage('   '),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.emptyName,
          ),
        ),
      );
    });
  });
}
