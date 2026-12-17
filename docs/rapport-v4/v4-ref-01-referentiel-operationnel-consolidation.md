# V4-REF-01 — Référentiel opérationnel de consolidation

**Date :** 11 décembre 2026  
**Nature :** synthèse documentaire de consultation et de pilotage — **aucune modification** du code, des données, des configurations ni des documents normatifs  
**Identifiant :** `v4-ref-01`  
**État du dépôt examiné :** arbre de travail au **11 décembre 2026** · `pubspec.yaml` `2.0.0+6132` · schéma SQLite **22** · sauvegarde format **2** / données **7**  
**Commit Git publié (HEAD `main`) :** `7158dbd` (2026-12-06) — *docs(v4): stabilize V4-07 published commit listing*  
**Écart critique :** les livraisons V4-08 → V4-10 et la chaîne V4-09-c1…c9 sont présentes dans l’arbre de travail et les rapports, mais **non encore publiées** dans le commit HEAD. Les mandats futurs doivent s’ancrer sur l’**état réel du working tree** (ou sur le commit qui l’absorbera), pas uniquement sur `origin/main`.

**Statut du présent document :** rapport de consultation. Il **ne remplace pas** les sources normatives listées ci-dessous.

---

## Méthode, étendue et limites

### Étendue consultée

| Zone | Contenu examiné |
|---|---|
| Instructions permanentes | `.cursor/rules/inventory-engineering.mdc` |
| Documents directeurs | `docs/inventory-documents-directeurs/*` (philosophie, UX, fondements, onboarding, durabilité, environnement distribué) |
| Références de version | `docs/Inventory-v3.md`, `docs/invetory-v4.md`, `docs/v4-contrats-actions-rappels.md`, `docs/testing.md` |
| Consolidation | `docs/rapport-v4/consololidation.md` ; audit `docs/rapport-v5/verification-consolidation-composantes-v4.md` |
| Rapports V4 | plan / C1 ; V4-01…V4-10 ; chaîne V4-09-c1…c9 ; reverse-engineering `docs/Inventory-resume-avancement-v1-v4.md` |
| Vision parallèle | `docs/Inventory-V5-Blueprint.md` (non implémentée — hors consolidation V4) |
| Code (ancrage, non audit) | structure `lib/` (shell, tree, engine, icons, backup, reminders) ; `pubspec.yaml` ; présence des modules cités |

### Limites explicites (mandat respecté)

- Pas de requalification exhaustive des historiques V1–V4.  
- Pas d’audit de qualité, de maturité ni de conformité générale.  
- Pas de nouvelles exigences, architectures alternatives ni chantiers proposés.  
- Pas de résolution des contradictions signalées.  
- Preuve tactile appareil et réception utilisateur formelle : **non rejouées** dans ce mandat.  
- Une intention documentée ≠ un acquis établi.

### Convention de lecture

| Mention | Sens |
|---|---|
| **Établi** | Décision approuvée et/ou comportement livré avec ancrage code/rapport |
| **Orientation** | Validée comme direction, sans mandat d’implémentation global |
| **Ouvert** | Explicitement non tranché ou qualification restante |
| **Réserve** | Incertitude, contradiction ou preuve partielle |

---

## 1. Instructions permanentes et règles de développement

### Éléments établis

**Source normative permanente :** `.cursor/rules/inventory-engineering.mdc` (référentiel d’ingénierie). Complété, sans le remplacer, par la philosophie et les principes UX.

**Obligations** (ne pas traiter comme facultatives) :

| Règle | Contenu opérationnel |
|---|---|
| Périmètre de mandat | Exécuter le mandat actif seulement ; pas d’ajout produit non approuvé ; arrêt à la livraison |
| Autorité | Propriétaire tranche les décisions produit ; distinguer décisions / hypothèses / recommandations / questions ouvertes |
| Comprendre avant d’agir | Consulter références, décisions, code et acquis avant d’intervenir |
| Réutiliser avant de créer | Chercher dans **toute** l’app les mécanismes analogues ; priorité : réutilisation → extension → extraction ; éviter les forks d’interaction |
| Socle arborescent (§4.1 / UX §2 bis) | Mutualiser gestes, session, géométrie, création rapide, sous-lignes, balayages ; spécialiser données, visibilité, contenu des contrôles, opérations métier |
| Préserver les acquis | Utilité, comportements attendus, intégrité, accessibilité, contrats applicables |
| Pas de perte silencieuse | Données, transformations destructives, migrations : autorisation applicable |
| Pas de commit / push / déploiement | Sans autorisation explicite |
| Correction à l’échelle de la cause | Pas de masquage par délais ou compensations arbitraires |
| Preuves proportionnées | Distinguer : implémenté · compilé · testé · installé · observé · réceptionné |

**Recommandations / conventions de travail** (fortes, mais non « lois » produit) :

- Idiomes Flutter/Dart du projet ; nommage selon responsabilité réelle.  
- Documentation proportionnée ; mettre à jour les références affectées plutôt que multiplier des versions concurrentes.  
- Commenter raisons et invariants non évidents, pas paraphraser le code.  
- Abstractions seulement si besoin réel.  
- Arrêter les optimisations lorsque l’objectif est satisfait.

**Documents directeurs permanents** (orientation conception, pas autorisation d’implémenter) :

- `Inventory-Philosophy.md` — mémoire matérielle ; pertinence, progressivité, utilité, mémoire ≠ planification, liberté ≠ productivité.  
- `Inventory-UX-Principles.md` — coût d’externalisation, manipulation directe, stabilité géométrique, réception multi-espaces.  
- Autres directeurs : fondements scientifiques, onboarding, durabilité technique, environnement distribué — consulter selon le sujet ; ne pas en déduire un mandat.

### Références

- `.cursor/rules/inventory-engineering.mdc`  
- `docs/inventory-documents-directeurs/Inventory-Philosophy.md`  
- `docs/inventory-documents-directeurs/Inventory-UX-Principles.md`  
- `docs/Inventory-v3.md` §A (autorité documentaire)

### Réserves

- Les règles Cursor utilisateur (commit, PR, concision) s’ajoutent au référentiel projet ; en cas de tension, le mandat actif et l’autorité propriétaire priment.  
- Une orientation directeur ≠ exigence de version.

---

## 2. Fondements architecturaux et mécanismes mutualisés

### Éléments établis

**Identité technique :** application Android locale, package `io.github.cometom3.inventory`, sans compte ni backend obligatoire, SQLite privé, `allowBackup="false"`.

**Couches** (ancrage reverse-engineering + code) :

```text
main / InventoryApp
  ├─ InventoryDatabase (Drift, schemaVersion 22)
  ├─ InventoryEngine          ← porte d’écriture métier
  ├─ ReminderScheduler        ← pont OS (MethodChannel + AlarmManager)
  └─ MainNavigationScreen
       ├─ InventoryTreeScreen × 3 (Biens / Stock / À acheter)
       ├─ ActionsTreeScreen
       └─ cloche → BellRemindersSheet
```

| Couche | Emplacement typique | Responsabilité |
|---|---|---|
| Présentation / navigation | `lib/app/` | écrans, shell 4 destinations, fiches, recherche, historique |
| Socle arbre | `lib/app/tree/` | gestes, session, coordinateur, géométrie, hiérarchie visuelle |
| Domaine | `lib/core/domain/` | `InventoryEngine`, modèles, politiques rappel / orthographe / linguistique titres |
| Persistance | `lib/core/database/` | Drift, CHECK métier, migrations (recreate si from &lt; 20) |
| Sauvegarde | `lib/core/backup/` | `.invbackup` format 2 / données 7 |
| Icônes | `lib/core/icons/` + `tool/gen_icon_dictionary.py` | catalogue, dictionnaire, résolveur, overrides |
| Rappels OS | `lib/core/reminders/` + Kotlin `android/.../reminders/` | planification ; **pas** vérité métier |

**Données :** une table `nodes` multiplexée par `space` (`goods` \| `stock` \| `to_buy`) + `node_type` ; racines permanentes (3 UUID). Actions = table `actions` (projection UI, **pas** 4ᵉ `space` SQL). Rappels = table `reminders` (cible action configurable ; lignes `node_id` legacy non planifiées).

**Mécanismes à réutiliser en priorité** (prochains mandats) :

| Mécanisme | Pourquoi |
|---|---|
| `lib/app/tree/*` | Grammaire tactile et géométrie communes aux 4 espaces |
| `InventoryEngine` | Seule API d’écriture métier |
| `InventoryTreeController` / reveal | Navigation contextuelle (cloche, recherche) |
| Création rapide vs `+` fiche | Déclencheurs communs ; contenu spécialisé |
| `InventoryIconCatalog` / `Dictionary` / `Resolver` | Icônes locales ; dictionnaire régénéré, pas édité à la main |
| `TitleLinguistics` / `TitleOrthography` | Pipelines distincts (résolution icône ≠ orthographe d’affichage) |
| Backup codec + recovery journal | Continuité ; post-restore `cancelAll` + `reconcileAll` |
| `ReminderPolicy` / cycle `1→3→7→14→30` | Récurrence métier testable sans OS |
| CHECK SQL + tests `docs/testing.md` | Contrats exécutables |

### Références

- `docs/Inventory-resume-avancement-v1-v4.md`  
- `docs/Inventory-v3.md` §E  
- `docs/v4-contrats-actions-rappels.md` §2  
- `docs/testing.md`  
- Code : `lib/app/main_navigation_screen.dart`, `lib/app/tree/`, `lib/core/domain/inventory_engine.dart`

### Réserves

- Pas d’audit qualité des fichiers volumineux (`inventory_tree_screen`, `inventory_engine`) : taille ≠ dette démontrée (`consololidation.md` §11).  
- Reverse-engineering cite parfois `2.0.0+6131` ; l’arbre courant est `+6132` (V4-10).

---

## 3. Contrats fonctionnels et ergonomiques

### Éléments établis (préservation attendue)

**Produit / identité**

- Mémoire matérielle générale ; inventaire partiel légitime ; autonomie locale.  
- Quatre espaces UI + cloche transversale (pas un 5ᵉ espace).  
- Pas de dates métier **nouvelles** exposées en V4 ; durées / fréquences pour la mémoire périodique.

**Arborescence / interaction (V3 + consolidations)**

- Gestes : clic, appui moyen (~350 ms) → sous-ligne, triple clic → création rapide, appui long (~850 ms) → drag, balayages contextuels.  
- Un geste à la fois (`TreeInteractionCoordinator`) ; stabilité géométrique (hold d’ancrage).  
- Densité / présentations V4-08-C2 ; traits de liaison V4-10 (rails coupés si branche close).  
- Titres stockés intacts ; orthographe d’affichage séparée.

**Biens / Stock / À acheter (socle V3, graduations V4)**

- Valorisation exclusive Biens ; objectifs Aucun / Vendre / Donner / Réparer.  
- Stock : 5 niveaux `1 / 3/4 / 2/4 / 1/4 / 0`.  
- À acheter : acquisition / abandon ; événements d’achat.

**Actions / rappels (contrats V4-02 + livraisons)**

- Action obligatoirement liée à un nœud Biens actif ; pas d’action orpheline.  
- Projection Actions (pas copie intégrale) ; création rapide = roulette ; objectifs → actions sans rappel.  
- Protection retrait / suppression tant qu’il existe des actions.  
- **Rappel configurable uniquement sur action** (V4-05-C6) ; cloche = rappels actuellement pertinents (`firstDue`) ; consultation sans effet métier.  
- Récurrence : premier rappel après un intervalle ; matin 08:00 locale ; report ponctuel défaut 1 j.  
- Notes d’action facultatives (plafond existant) — stockage établi ; enrichissement UX = orientation.

**Persistance**

- SQLite 22 ; backup format 2 / données 7 (actions + notes + reminders) ; imports 1–7.

### Orientations documentées mais non livrées / non réceptionnées comme acquis

| Sujet | Statut |
|---|---|
| Découvrabilité des gestes | Orientation consolidation §3 |
| Assistance contextuelle aux durées (V4-06) | Planifié ; non livré |
| Qualification appareil des notifications (consolidation §9) | Ouverte |
| Enrichissement informationnel Actions au-delà de `notes` | Orientation §8 ; pas de nouveaux champs validés |
| Onboarding / sync / Windows | Hors V4 actif ou reporté |
| Vision V5 (documents / Analyse) | Blueprint distinct ; non implémentée |

### Références

- `docs/invetory-v4.md` Partie I  
- `docs/v4-contrats-actions-rappels.md`  
- `docs/Inventory-v3.md` §§B–D  
- Rapports V4-03…V4-05, V4-07, V4-08, V4-10  
- `docs/rapport-v4/consololidation.md`

### Réserves / contradictions documentaires

1. **Rappels Stock :** `invetory-v4.md` §6 et V4-05-C6 imposent Actions uniquement ; les §§8, 11 et passages Partie II du même blueprint **conservent** encore le langage « rappel Stock / suspension à zéro ». **Comportement code à privilégier :** C6 (pas de rappel nœud planifié). Ne pas rouvrir sans décision explicite.  
2. Blueprint V4-00-C1 : statut « en attente de réception utilisateur » alors que de nombreux mandats aval sont déjà livrés — la réception globale V4 reste distincte des livraisons partielles.  
3. V4-07 : consolidation technique livrée ; réception utilisateur formelle encore signalée en attente dans son rapport (installations ultérieures V4-08…V4-10 sur Motorola documentées séparément).

---

## 4. Particularités des quatre espaces

### Commun (établi)

- Socle arborescent mutualisé ; navigation barre inférieure ; cloche AppBar.  
- Création rapide (triple clic) vs création complète (`+`) — même mécanique, contenu différent.  
- Identité des nœuds Biens comme vérité matérielle pour Actions.

### Par espace

| Espace | Finalité | Responsabilités / comportements spécifiques | Données |
|---|---|---|---|
| **Biens** | Ce que je possède | Emplacements, biens, contenants ; valorisation ; objectifs ; retrait / historique ; médias ; création d’action depuis le contexte | `space=goods` |
| **Stock** | Ce que je consomme | Niveaux 5 crans ; identité produit ; mouvements ; **pas** de trailing rappel nœud (C6) | `space=stock` |
| **À acheter** | Ce dont j’ai besoin | Besoins, acquisition → Biens/Stock, abandon ; présentation V4-08-C2 : ancêtres dépliés = **icônes seules** | `space=to_buy` |
| **Actions** | Intentions liées aux Biens | Projection dérivée ; feuilles = actions ; trailing fréquence ; balayage rappel ; chemin condensé `A › B › C` (C2) | table `actions` + projection nœuds Biens |

### Différences intentionnelles (ne pas « corriger » sans mandat)

- Contenu triple clic : champ texte (Biens/Stock/À acheter selon règles) vs roulette (Actions).  
- Opérations métier et balayages selon `TreeGesturePolicy` / espace.  
- Trois présentations densifiées V4-08-C2.  
- Actions hors enum `InventorySpace` SQL.

### Harmonisation déjà identifiée (orientations — pas liste de bugs nouveaux)

Issues du registre consolidation (`consololidation.md` §§3–5, 12) et de l’audit de vérification :

- découvrabilité inégale des gestes (aide partielle) ;  
- finition / cohérence visuelle et comportementale entre espaces ;  
- fluidité des parcours quotidiens ;  
- restitution des notes d’action (sous-ligne / notification) jugée limitée face à l’exemple de référence — **sans** nouveau modèle validé.

Ne pas engager de nouvelle chasse aux divergences hors ces orientations.

### Références

- `docs/invetory-v4.md` §§2, 4–5  
- `docs/Inventory-v3.md` §B  
- `docs/rapport-v4/v4-08-c2-trois-presentation-arborescences.md`  
- `docs/rapport-v4/v4-05-c6-recentrage-rappels-actions.md`  
- `docs/inventory-documents-directeurs/Inventory-UX-Principles.md` §2 bis

### Réserves

- Les écarts d’aide (`HelpScreen`) vs grammaire réelle illustrent le besoin de découvrabilité ; ils n’autorisent pas un tutoriel imposé.

---

## 5. Conventions de réalisation, livraison et validation

### Processus établi (pratique des mandats V3–V4)

1. **Mandat** borné (objectif, périmètre, hors-périmètre, contraintes).  
2. **Consultation** des références et de l’existant avant conception.  
3. **Réalisation** ciblée ; réutilisation du socle ; incrément `pubspec` / `versionCode` lorsque l’APK change.  
4. **Vérifications techniques :** `flutter analyze` (fichiers touchés) ; `flutter test --concurrency=1` (socle ou sous-ensemble) ; tests ajoutés seulement pour contrats approuvés / régressions.  
5. **Build APK arm64 debug** → dépôt typique sous `dist/android/…`.  
6. **Installation :** `adb -s <id> install -r <apk>` — **jamais** `flutter install` (`docs/dev-adb.md`) ; préserver les données (`firstInstallTime`).  
7. **Observation appareil** (Motorola de référence) pour gestes, clavier, notifications. Discipline interactive et sobriété des preuves : référentiel permanent **§7.3**, `docs/dev-adb.md` (qualification interactive), `tool/adb_inventory.py` (V4-REF-03).  
8. **Rapport** dans `docs/rapport-vN/` + annexes `_vN-…/` ; mise à jour des pointeurs de référence affectés (`invetory-v4.md`, contrats, testing si contrat).  
9. **Arrêt** — pas d’enchaînement automatique.

### Niveaux de qualification (ne pas confondre)

| Niveau | Signifie |
|---|---|
| Réalisé / compilé | Code produit ; analyse / build OK |
| Testé (socle) | Assertions automatisées du périmètre |
| Installé | APK sur appareil ; données préservées ou non selon mandat |
| Observé | Parcours exercés (captures, mesures) |
| Réception utilisateur | Accord explicite du propriétaire sur le périmètre rencontré |
| Validation finale de cycle | Décision de clôture (ex. V3-FINAL) — distincte des livraisons partielles |

Aucun niveau ne se substitue automatiquement aux autres (`testing.md` ; référentiel §11).

### Documentation / nomenclature

| Élément | Convention observée |
|---|---|
| Rapport mandat | `docs/rapport-v4/v4-NN[-cK]-slug.md` |
| Annexes | `docs/rapport-v4/_v4-NN[-cK]/` |
| Identifiant | `v4-NN` / `v4-NN-cK` dans l’en-tête |
| APK | nommage descriptif + version + abi |
| Verdict | proportionné au périmètre vérifié ; « Arrêt » fréquent en fin de rapport |
| Documents historiques | Conservés ; référence courante = blueprint / contrats / V3, pas le rapport le plus ancien |

### Références

- `docs/testing.md`  
- `docs/dev-adb.md`  
- `.cursor/rules/inventory-engineering.mdc` §§10–13  
- Exemples : rapports V4-08-C2, V4-09-c9, V4-10

### Réserves

- Beaucoup de livrables V4-08…V4-10 / V4-09 sont **non commités** au HEAD actuel : la « livraison dépôt » Git ≠ livraison appareil.  
- Install Motorola parfois bloquée (ADB) dans un rapport puis reprise dans un autre — vérifier l’état ADB à chaque mandat appareil.

---

## 6. Chantiers parallèles de consolidation

Source d’orientations : `docs/rapport-v4/consololidation.md` §12 (pas d’ordre imposé). États confrontés aux rapports V4 et à l’audit `verification-consolidation-composantes-v4.md`, actualisés au 11 déc. 2026.

| Chantier | Objectif | Périmètre | Avancement | Acquis | Restes / réception | Interdépendances |
|---|---|---|---|---|---|---|
| **Découvrabilité** | Rendre les gestes existants accessibles | Aide / affordances — sans imposer tutoriel | Orientation ; écart aide vs grammaire noté | Grammaire riche en place | Pas de mandat de réalisation dédié livré | Touche tous les espaces |
| **Cohérence / finition** | Raffiner détails UX/visuels | Marges, libellés, focus, états… | Partiel via V4-08, V4-10 | Densité, traits liaison | Orientation large non close | Socle `tree/` |
| **Fluidité** | Parcours quotidiens | Création, navigation, contexte | Orientation | Mécanismes rapides existants | Qualification usage réel | Seeds / usage propriétaire |
| **Bibliothèque d’icônes (V4-09…)** | Couverture graphique | Catalogue local Material + originaux | **Chaîne c1–c7 livrée** (working tree) ; ~**1212** clés | Catalogue enrichi ; planches | Réception visuelle manuelle | Alimente résolution titres |
| **Traitement titres / lexique (V4-09-c2…c9)** | Résolution auto pertinente | Linguistique + dictionnaire | **c8–c9 livrés** (qualification sémantique c9) | Dictionnaire consolidé ; tests icons | Réception manuelle ; ambiguïtés résiduelles | Dépend catalogue ; local only |
| **Actions informationnelles** | Contexte d’intention | Notes / saisie / restitution | `notes` établies (V4-05-C4) | Stockage + sous-ligne limitée | Orientation §8 ouverte | Rappels / cloche (restitution) |
| **Rappels Android** | Fiabilité notifications | Config → OS → réception | Infra livrée (V4-04/C2, V4-05) | Planification AlarmManager | **Qualification appareil ouverte** (consolidation §9) | Permissions / OEM |
| **Seeds réalistes** | Corpus d’usage | Formulations propriétaire | Corpus textuel dans consolidation ; seed technique C8 distinct | C8 démo technique | Corpus §10 ≠ seed C8 | Icônes, Actions, rappels |
| **Dette technique** | Ciblée si impact réel | Socle | Orientation ; pas de campagne | Option C arbre déjà extraite | Pas de refonte imposée | Tout chantier touchant `tree` / engine |

**Chantiers de réalisation V4 déjà structurants (hors registre §12 mais actifs dans l’historique récent) :**

| ID | État synthétique |
|---|---|
| V4-00-C1 → V4-05 | Cœur Actions / rappels / cloche **livré** (sous réserves de réception globale) |
| V4-06 | Assistance durées — **non engagé** |
| V4-07 | Sauvegarde V4 — **technique livrée** ; réception formelle en attente dans le rapport |
| V4-08 / C1 / C2 | Hiérarchie visuelle / densité / 3 présentations — **livré** `+6131` |
| V4-09 + c1…c9 | Icônes + lexique — **chaîne livrée** dans le working tree ; prêt réception manuelle (c9) |
| V4-10 | Traits de liaison — **livré / installé** `+6132` · Motorola **8132** |

**Parallèle hors consolidation V4 :** préparation V5 (`docs/Inventory-V5-Blueprint.md`, `docs/rapport-v5/*`) — vision documents / Analyse ; **ne pas confondre** avec les mandats de maturation V4. L’audit de consolidation a été rangé sous `rapport-v5/` mais porte sur V4.

### Références

- `docs/rapport-v4/consololidation.md`  
- `docs/rapport-v5/verification-consolidation-composantes-v4.md`  
- Rapports `v4-08*`, `v4-09*`, `v4-10*`, `v4-07*`

### Réserves

- Le fichier d’orientations s’appelle `consololidation.md` (faute de frappe historique) ; un seul exemplaire trouvé sous `rapport-v4/` (l’audit V5 pointe parfois `rapport-v5/consololidation.md`).  
- Orientations validées ≠ autorisation d’implémenter tout le périmètre (§13 consolidation).

---

## 7. Décisions structurantes et acquis à préserver

### Décisions permanentes (remise en cause = arbitrage propriétaire)

- Identité : mémoire matérielle locale ; pas de productivité / agenda / tâches orphelines.  
- Quatre espaces + cloche ; arborescence = socle commun.  
- Une écriture métier via `InventoryEngine` ; intégrité hiérarchique (racines, anti-cycles, frontières d’espaces).  
- Réutilisation réelle des mécanismes d’interaction (UX §2 bis / ingénierie §4.1).  
- Pas de perte silencieuse de données ; backup versionné.  
- Tests : protéger les contrats approuvés ; pas de quotas de couverture.

### Décisions de version V4 (fermées — ne pas rouvrir sans décision explicite)

Liste non exhaustive, ancrée blueprint §12 + contrats + C6 :

- Pas de dates métier V4 nouvelles ; pas de lots / Stock spécialisé alimentaire.  
- Action toujours liée à Biens ; protection retrait ; objectifs → actions (anti-doublon `origin`) ; retrait manuel d’action d’objectif sans recréation auto.  
- **Rappel = action uniquement** (V4-05-C6) ; pas de conversion auto des rappels nœud legacy.  
- Paramètres rappel : intervalle jours ; cycle UI 1/3/7/14/30 ; 08:00 ; snooze libre défaut 1 j.  
- Cloche = pertinence `firstDue` ; consultation sans mutation.  
- Projection Actions (emplacements visibles ; biens seulement s’ils portent une action).  
- Stock 5 niveaux ; backup données 7.  
- Présentations V4-08-C2 et correction de rails V4-10 comme acquis de livraison (sous réserve de réception utilisateur formelle si exigée).

### Choix propres à une phase / artefact

- Reconstruction propre SQLite si migration from &lt; 20 (ARCH-04-C2) — politique de **développement**, distincte de la continuité des versions distribuées.  
- APK debug arm64 comme véhicule de réception courante.  
- Catalogue icônes Material + overrides locaux ; dictionnaire généré.

### Orientations encore ouvertes

- Branches Actions devenues inutiles ; modalités fines si contexte Biens absent.  
- V4-06 suggestions de durée.  
- Qualification réelle des notifications OEM.  
- Continuité / politique de mise à jour des versions distribuées vs recreate de développement.  
- Modalités concrètes des orientations consolidation §§3–5, 8, 11.  
- Périmètre V5 (documents) — hors consolidation V4.

### Acquis dont la remise en question exige une décision explicite

Grammaire tactile validée ; exclusivité des sessions d’interaction ; trois racines permanentes ; modèle `nodes`+CHECK ; Actions/rappels tels que C6 ; non-destruction des lignes rappel nœud legacy ; clés `icon_key` manuelles ; titre utilisateur intact ; densités/présentations retenues ; local-only (pas de cloud imposé).

### Références

- `docs/invetory-v4.md` §§12–13  
- `docs/v4-contrats-actions-rappels.md`  
- `docs/Inventory-v3.md`  
- `docs/rapport-v4/v4-05-c6-recentrage-rappels-actions.md`  
- `docs/rapport-v4/consololidation.md` §13

### Réserves

- Harmoniser le langage résiduel « rappel Stock » du blueprint avec C6 relève d’une **clarification documentaire** future éventuelle — hors présent mandat.

---

## Synthèse — règles essentielles pour les prochains mandats

1. **Ancrer** chaque mandat sur : ingénierie permanente · UX §2 bis · référence V3 · blueprint/contrats V4 · orientation consolidation si applicable · **code et working tree réels**.  
2. **Ne pas élargir** le produit : consolider / corriger / enrichir une capacité existante ; V5 et V4-06 restent hors scope sauf mandat dédié.  
3. **Réutiliser** `tree/`, `InventoryEngine`, icônes, backup, politiques rappel — pas de second moteur gestuel ni de page/dialogue/grammaire nouveaux sans décision.  
4. **Préserver** les décisions fermées (surtout rappels = Actions, projection, intégrité, local, densités retenues).  
5. **Distinguer** orientation validée ≠ autorisation d’implémenter ; rapport favorable ≠ réception globale.  
6. **Qualifier** explicitement le niveau de preuve atteint ; Motorola + ADB selon `dev-adb.md` pour tout enjeu tactile ou notification.  
7. **Documenter** sous `docs/rapport-v4/` avec annexes ; mettre à jour les pointeurs affectés ; **s’arrêter** à la livraison.  
8. **Signaler** contradictions (ex. langage Stock rappel vs C6 ; HEAD Git vs working tree) sans les « résoudre » silencieusement dans le code.

---

## Verdict

| Critère | Résultat |
|---|---|
| Couverture des 7 axes du mandat | **Oui** |
| Ancrage références + état dépôt | **Oui**, avec réserves Git / contradictions documentaires signalées |
| Substitution aux normes | **Non** — document de consultation uniquement |
| Code / données / normes modifiés | **Non** |
| Objectif « faciliter rédaction de mandats cohérents » | **Satisfait dans le périmètre documentaire vérifié** |

**Verdict final : OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — synthèse opérationnelle livrée ; prêt à servir de base de pilotage pour les mandats de consolidation suivants, sous réserve de consulter les sources normatives pour tout détail contractuel.

**Arrêt** — aucune correction ni chantier suivant engagé.
