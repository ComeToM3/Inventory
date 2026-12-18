# Inventory — Point d'entrée des instructions d'ingénierie (GitHub Copilot)

Ce fichier est un **point d'entrée**. Il ne contient aucune règle propre. Les instructions applicables sont celles des références ci-dessous, communes à Cursor et à GitHub Copilot. En cas d'écart, elles prévalent sur ce fichier et sur toute ancienne version de celui-ci.

Avant toute intervention, lire et appliquer :

1. **Référentiel universel de jugement et d'ingénierie logicielle** (niveau 1, permanent) : [`.cursor/rules/inventory-engineering.mdc`](../.cursor/rules/inventory-engineering.mdc).
2. **Règles d'ingénierie propres à Inventory** (niveau 2) : [`.cursor/rules/inventory-project.mdc`](../.cursor/rules/inventory-project.mdc). Elles portent les références, la préservation cumulative, le socle arborescent, les données et le versionnement, la discipline Android, les niveaux de preuve, les rapports et le cycle courant.
3. **Point d'entrée de la gouvernance documentaire** : [`docs/INDEX.md`](../docs/INDEX.md). Il indique quel document consulter, son autorité et son statut, ainsi que le cycle en cours.

Selon la nature de l'intervention :

| Intervention | Référence |
|---|---|
| Fonctionnement attendu (exigences `ARB`, `TAC`, `RAP`, `BIE`…) | [`docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`](../docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md) |
| Actions et rappels (détail contractuel) | [`docs/v4-contrats-actions-rappels.md`](../docs/v4-contrats-actions-rappels.md) |
| Finalité et principes ergonomiques | [`docs/inventory-documents-directeurs/`](../docs/inventory-documents-directeurs/) |
| Tests automatisés et sorties de qualification | [`docs/testing.md`](../docs/testing.md) |
| Appareil Android, installation, `versionCode` | [`docs/dev-adb.md`](../docs/dev-adb.md) et `tool/adb_inventory.py` |
| Historique, preuves, dispositions remplacées | [`docs/INDEX-ARCHIVES.md`](../docs/INDEX-ARCHIVES.md) |

Les fichiers `.mdc` sont du Markdown précédé d'un en-tête de métadonnées propre à Cursor : leur contenu s'applique intégralement.

Les versions antérieures de ce fichier (règles V1/V2 autonomes) sont **historiques**. Leurs dispositions encore applicables sont reprises dans les références ci-dessus ; les autres ont été remplacées (référentiel fonctionnel, section 21). Ne pas les réintroduire.
