# V3-FINAL-02 — Établissement de la référence V3 et consolidation documentaire

**Date :** 4 décembre 2026  
**Nature :** documentaire et organisationnelle — aucune modification applicative  
**Référence applicative retenue :** `2.0.0+4098` / Motorola **6098** / schéma SQLite **18** / sauvegarde format **2** · données **4**  
**Verdict :** **RÉFÉRENCE V3 ÉTABLIE SOUS RÉSERVES**

---

## 1. Résumé exécutif

La référence V3 courante est établie dans `docs/Inventory-v3.md` (sections A–I). Un futur agent peut y lire finalité, espaces, capacités, architecture par pointeurs, réserves, Windows/sync et transition V4, sans reconstruire toute l’histoire.

Le plan directeur du 25 novembre est préservé en **annexe historique** dans le même fichier. `docs/testing.md` et le bandeau de `docs/invetory-v4.md` / `docs/blueprint.md` sont alignés. Une **convention de nommage** des rapports est proposée (non appliquée en masse).

Inventory n’est ni achevé ni certifié ; la poursuite du développement est documentairement préparée.

---

## 2. Référentiel consulté

| Source | Usage |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Gouvernance, maturité, non-modification du référentiel |
| Documents directeurs | Finalité permanente |
| `Inventory-v3.md`, `invetory-v4.md`, `testing.md` | Cibles d’actualisation / frontière |
| FINAL-01, ARCH-01…05 | Preuves et réserves |
| Organisation `docs/`, `lib/app/tree/`, contrats backup/schéma | État réel |
| `blueprint.md`, `essential-doc.md` | Reclassement historique |

---

## 3. Référence applicative retenue

| Élément | Valeur |
|---|---|
| Version | `2.0.0+4098` |
| versionCode arm64 | **6098** |
| ApplicationId | `io.github.cometom3.inventory` |
| Plateforme de référence | Android ARM64 (Motorola) |
| SQLite | Schéma **18** |
| Sauvegarde | `.invbackup` format **2**, données **4** |
| Socle | +112 / ~4 skip / 0 fail |
| Analyse | 0 erreur, 0 warning, 3 info |
| Réception globale | FINAL-01 favorable sous réserves |

Preuves contextualisées — pas une certification exhaustive.

---

## 4. Capacités fonctionnelles actuelles

Voir `docs/Inventory-v3.md` §B–D et §G. Synthèse :

- **Implémentées et largement reçues :** trois espaces, arbre, création rapide/complète, gestes consolidés Option C, sous-ligne, Stock / À acheter, orthographe d’affichage, icônes, moteur de sauvegarde.
- **Implémentées avec limite de preuve FINAL-01 :** SAF UI, recherche UI bout-en-bout, certaines opérations métier UI.
- **Reportées :** Windows autonome, transfert croisé démontré sur Windows, synchronisation.
- **Non approuvées pour implémentation :** périmètre V4 (Actions, rappels, Stock temporel).

---

## 5. Références architecturales et technologiques

| Thème | Où lire |
|---|---|
| Stack Flutter / Drift / SQLite 18 | Code + `Inventory-v3.md` §E–F |
| Moteur métier | `lib/core/domain/inventory_engine.dart` |
| Interaction arbre Option C | `lib/app/tree/*` · rapports ARCH-02/03 |
| Assainissement schéma | ARCH-04 + C1–C3 |
| Sauvegarde | `lib/core/backup/` · V3-05-A · tests |
| Socle tests | `docs/testing.md` |
| ADB | `docs/dev-adb.md` |

Pas de nouvel audit ; pas de duplication massive des rapports ARCH.

---

## 6. Documents actuels et responsabilités

| Catégorie | Exemples | Autorité |
|---|---|---|
| Directeurs permanents | `inventory-documents-directeurs/*` | Finalité / UX / science / onboarding |
| Référentiel ingénierie | `.cursor/rules/inventory-engineering.mdc` | Jugement permanent |
| Blueprint de version V3 | `Inventory-v3.md` §A–I | **Référence courante V3** |
| Blueprint version future | `invetory-v4.md` | Orientation seulement |
| Référentiel opérationnel tests | `testing.md` | Filet permanent |
| Opérationnel ADB | `dev-adb.md` | Environnement |
| Rapports de mandat | `rapport-v3/*.md` | Mémoire / preuves |
| Clôture V2 | `Inventory-v2.md`, `rapport-v2/` | Historique |
| Blueprint / essential V1 | `blueprint.md`, `essential-doc.md` | Historique (reclassés) |
| Annexes temporaires | `rapport-v3/_v3-*`, `tmp/` | Non autorité |

Une seule référence courante pour les contrats V3 : **`Inventory-v3.md` §A–I**.

---

## 7. Documents actualisés et justification

| Fichier | Action | Justification |
|---|---|---|
| `docs/Inventory-v3.md` | Référence courante §A–I ; plan 25 nov. en annexe | Corriger statut « validations en attente » / schéma 15 dépassés |
| `docs/testing.md` | Lien référence V3 + portée relative des validations + rappel skips | Cohérence FINAL-01/02 |
| `docs/invetory-v4.md` | Bandeau prérequis / frontière | Éviter confusion V3/V4 |
| `docs/blueprint.md` | Marqué historique ; pointeur V3 | Ne plus se présenter comme référence active |
| `docs/rapport-v3/v3-final-02-…md` | Création | Livrable du mandat |

---

## 8. Documents historiques préservés

- Tous les `docs/rapport-v3/v3-*.md` et corrections C* (identifiants inchangés).
- Annexe plan directeur dans `Inventory-v3.md`.
- `rapport-v1/`, `rapport-v2/`, `Inventory-v2.md`.
- Sous-dossiers `_v3-*` (captures / vérifs d’époque).

Aucune réécriture rétroactive des décisions anciennes.

---

## 9. Obsolescences documentaires identifiées

| Situation | Traitement |
|---|---|
| `Inventory-v3.md` (avant FINAL-02) comme plan « en attente » | **Actualisé** (référence courante) |
| `blueprint.md` / `essential-doc.md` comme autorité | **Reclassés** historiques |
| Mentions schéma 15 / « validation UI en attente » dans l’annexe | Conservées comme texte historique ; surmontées par §A–I |
| `invetory-v4.md` sans lien V3 | **Bandeau** ajouté |
| Typo nom fichier `invetory-v4.md` | Signalée — renommage = arbitrage (liens existants) |
| `docs/Inventory-documents-directeurs.zip` | Archive ; directeurs = dossier décompressé |
| Multiples rapports ARCH le même jour | Historiques utiles ; ordre logique ≠ ordre d’exécution |

**Ne pas supprimer** sans arbitrage : zip, `_v3-*`, `essential-doc.md`, `raodmap-v1/`, `road-sheet-v1.md`.

---

## 10. Convention de nommage proposée

**Statut :** proposition — **non appliquée** en masse (attente approbation).

### Objectifs

Distinguer **ordre d’exécution réel** et **identifiant logique de mandat** (ex. ARCH-04 avant ARCH-03).

### Structure proposée

```text
<seq>-<cycle>-<domaine>-<mandat>[-<correction>]-<objet-kebab>.md
```

| Champ | Règle |
|---|---|
| `seq` | `0001`, `0002`… ordre chronologique d’exécution dans le dépôt `rapport-<cycle>/` |
| `cycle` | `v3`, `v4`, `gov`, `env`… |
| `domaine` | `plan`, `feat`, `arch`, `stab`, `test`, `final`, `gov`, `env`… |
| `mandat` | Identifiant logique stable (`arch-04`, `06-i`, `final-01`) |
| `correction` | Optionnel `c1`, `c2`… |
| `objet` | Titre court kebab |

Dossiers : conserver `docs/rapport-v3/` (cycle). Ne pas encoder la séquence dans le nom de dossier.

Fichiers annexes (captures) : rester dans `_…/` ou `dist/` sans entrer dans la séquence principale.

---

## 11. Échantillon de classement chronologique

Ordre d’exécution approximatif (dates de rapport + enchaînement connu). **Incertitude :** plusieurs mandats le même jour civil ; l’ordre ARCH du 4 déc. s’appuie sur les renvois mutuels (04 avant 03) et le récit de clôture, pas sur des timestamps Git de création des fichiers de rapport.

| seq proposé | Fichier actuel | Note |
|---|---|---|
| 0001 | `v3-00-plan-directeur.md` | 25 nov. |
| … | `v3-01` … `v3-06-j` | Selon dates rapport |
| … | `v3-stab-01*.md` | 3–4 déc. |
| 00xx | `v3-arch-01-…` | 4 déc. |
| 00xx+1 | `v3-arch-02-…` | |
| 00xx+2 | `v3-arch-04-…` puis `c1` `c2` `c3` | **Exécuté avant arch-03** |
| 00xx+6 | `v3-arch-03-…` | Après 04-C3 |
| 00xx+7 | `v3-arch-05-…` | |
| 00xx+8 | `v3-final-01-…` | |
| 00xx+9 | `v3-final-02-…` (présent rapport) | Convention actuelle conservée |

Exemple renommé (illustratif seulement) :

`0042-v3-arch-arch-04-c3-correction-bulles-balayages.md`  
`0043-v3-arch-arch-03-consolidation-architecturale-arborescence.md`

---

## 12. Plan de traitement documentaire éventuel

Sous réserve d’arbitrage utilisateur :

1. Approuver ou amender la convention §10.  
2. Script de renommage + table de correspondance (un mandat dédié).  
3. Décider du renommage `invetory-v4.md` → `Inventory-v4.md`.  
4. Archiver ou annoter `essential-doc.md` / `raodmap-v1` / zip directeurs.  
5. Ne pas fusionner les rapports historiques.

**Hors scope technique (signalement seulement) :** `tmp/final01/`, scripts `tool/v305a_*`, APK multiples dans `dist/android/` — hygiène possible en mandat distinct, sans refactor applicatif.

---

## 13. Réserves et limites de validation

Registre détaillé : `Inventory-v3.md` §G (reprend FINAL-01 + ARCH-05).

Limite générale : portée relative des validations (`testing.md` + référentiel §8).

---

## 14. Positionnement de Windows et de la synchronisation

| Ambition | Statut |
|---|---|
| Android local V3 | Référence établie |
| Windows autonome | Reporté — non abandonné |
| Transfert `.invbackup` inter-plateformes | Ambition F10 ; Windows requis |
| Sync réseau / familiale | Hors V3 active |

La clôture documentaire V3 **n’est pas** une clôture multiplateforme.

---

## 15. Évaluation qualitative de la maturité

| Dimension | Lecture |
|---|---|
| Fonctionnelle | Trois espaces et règles métier cohérents ; réserves de preuve UI ciblées |
| Ergonomique | Grammaire interactionnelle consolidée et reçue sur 6098 ; perfection non visée |
| Technique | Option C, schéma 18, socle tests, sauvegarde moteur ; SAF UI et politique de màJ distribuée ouvertes |
| Organisationnelle | Référence unique V3 + historique préservé ; convention de noms à approuver |

Maturité ≠ achèvement.

---

## 16. Préparation de la transition vers V4

- Lire `Inventory-v3.md` §A–I puis `invetory-v4.md`.  
- Réutiliser moteur, arbre, schéma 18, sauvegarde, `testing.md`.  
- Ne pas anticiper le modèle Actions / rappels dans SQLite sans mandat.  
- **Ne pas démarrer V4-00** dans ce mandat.

---

## 17. Fichiers modifiés

- `docs/Inventory-v3.md`
- `docs/testing.md`
- `docs/invetory-v4.md`
- `docs/blueprint.md`
- `docs/rapport-v3/v3-final-02-etablissement-reference-v3.md` (créé)

Aucun fichier `lib/`, test, schéma, APK, référentiel permanent.

---

## 18. Décisions nécessitant un arbitrage

1. Approuver / amender / rejeter la **convention de nommage** §10 et un plan de renommage.  
2. Renommer ou non `invetory-v4.md`.  
3. Sort des documents V1 (`essential-doc`, roadmaps, zip).  
4. Priorité d’une **vérification SAF** isolée avant toute distribution.  
5. Politique de **mise à jour** des installs existantes vs reconstruction propre.  
6. Ouverture ou non de **V4-00** vs autres chantiers (Windows, hygiène `dist/`/`tmp/`).

---

## 19. Verdict contextualisé

### **RÉFÉRENCE V3 ÉTABLIE SOUS RÉSERVES**

La référence courante est intelligible et exploitable. Les réserves portent surtout sur : convention de noms non encore appliquée, preuves SAF/UI partielles, arbitrages multiplateforme / distribution.

Ce n’est pas une déclaration de produit terminé, exempt d’anomalies ou définitivement stabilisé.

**Arrêt :** mandat terminé. Pas de V4-00. Attente arbitrage utilisateur pour la suite.
