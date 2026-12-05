import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_name.dart';

void main() {
  group('InventoryName.display', () {
    test('capitale initiale de chaque mot entièrement en minuscules', () {
      expect(InventoryName.display('chambre'), 'Chambre');
      expect(InventoryName.display('sac de camping'), 'Sac De Camping');
      expect(
        InventoryName.display('sac de randonee north face'),
        'Sac De Randonee North Face',
      );
      expect(InventoryName.display('boîte de vis M4'), 'Boîte De Vis M4');
      expect(InventoryName.display('cuchilo de cosina'), 'Cuchilo De Cosina');
      expect(
        InventoryName.display('boite de fishing gear'),
        'Boite De Fishing Gear',
      );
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
        'Sac De Camping MSR',
      );
      expect(InventoryName.display('cable USB'), 'Cable USB');
      expect(InventoryName.display('boite de vis M4'), 'Boite De Vis M4');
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
