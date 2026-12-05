# Vérifications V3-03-A

Copie isolée, données synthétiques. Aucune installation sur le Motorola.

`flutter test test/v303a_quick_donate_test.dart` : réussi.

- Création d’un bien `sac de camping MSR` sous un emplacement : nom conservé, affichage `Sac De Camping MSR`, quantité 1, objectif `none`, valorisation financière 0, sans photo.
- Modification de la quantité seule : le nom reste `sac de camping MSR`.
- Objectif `donate`, puis `sell`, puis `none`, puis de nouveau `donate`.
- Export format 2 / données 4. Restauration : objectif `donate`, quantité 2, bien actif.
- La valorisation 0 $ est en base avant l’export. À l’import, la règle déjà présente (`normalizeLegacyNode`) transforme un montant financier 0 en valorisation absente. Comportement antérieur, non modifié.

Compilation : `flutter build apk --debug --target-platform android-arm64` réussie.
Artefact : `dist/android/Inventory-v3-03a-debug-arm64.apk` (91 621 634 octets).
Même `applicationId` que la version 2.0.0. Signature de débogage, distincte de la signature de production. Non installé.
