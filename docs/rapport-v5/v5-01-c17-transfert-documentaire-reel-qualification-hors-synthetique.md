# V5-01-C17 — Transfert documentaire réel et qualification hors environnement synthétique

**Cycle :** V5-01-C17  
**Date :** 2026-12-09 / 2026-12-10  
**Statut :** Mandat terminé — en attente de décision propriétaire  
**Orientation propriétaire :** B — poursuite recherche, **sans** intégration produit  
**Périmètre :** Laboratoire V5-01 uniquement (aucun commit / push / fusion)

---

## 1. Mission

Confronter la référence **C16 figée** à des documents indépendants du générateur C10 ; caractériser t0398 ; débloquer un corpus admissible ; mesurer le transfert ; exécuter le composite sur Motorola Moto G24 Power ; actualiser trajectoires statistique et commerciale.

---

## 2. Référence C16 figée

Emplacement : `experiments/v5_01_lab/assets/corpus/real_public/results_c17/c16_frozen_ref/`

| Élément | Valeur |
|---|---|
| Modèle | Qwen3-4B-Instruct-2507 Q4_K_M |
| Pipeline | coerce_num (C14) + `active_resolve_total_c16` |
| Indépendant C16 | n=96 → **99,0 %** exactitude stricte ; **1,04 %** silencieux |
| Intégrité | `SHA256SUMS.txt` (éval, resolve C15/C14, GGUF, summary) |
| Modification C16 | **aucune** avant / pendant la première confrontation |

Caractérisation t0398 : `C17_T0398_CHARACTERIZATION.json` (non corrigé volontairement).

---

## 3. Corpus hors C10 acquis

| Classe | n | Nature | Droits |
|---|---|---|---|
| `real_fcc` | 2 | Facturation télécom réelle (public inspection) | Recherche avec réserve |
| `artificial_non_c10` | 12 | Reçus synthétiques HF (Apache-2.0) | Éval OK ; **pas** transactions réelles |
| `lab_demo_non_c10` | 3 | Démos lab | Interne |
| `owner_pending` | 0 | Retail réel Inventory-type | **Bloqué** — contribution propriétaire |

Registre : `C17_SOURCES_RIGHTS_REGISTRY.json`  
Demande : `C17_OWNER_REQUEST_REAL_DOCS.md`

**Obstacles levés :** absence totale de documents hors C10 ; chemin de réutilisation explicite pour reçus artificiels tiers.  
**Obstacles restants :** volume retail réel ; licence commerciale FCC ; autorisation propriétaire ; réserve préentraînement Qwen3.

---

## 4. Transfert initial (sans adaptation)

Script : `tooling/c17_transfer_eval.py`  
Résultats : `C17_TRANSFER_SUMMARY.json`, `BASELINE`, `RESOLVED`

### 4.1 Vue d’ensemble (n=17) — ne pas agréger avec C10

| Couche | Exactitude stricte | Silencieux | Abstention |
|---|---|---|---|
| Baseline générative | 82,4 % | 5,9 % | 11,8 % |
| Après résolution C16 | **94,1 %** | **5,9 %** | 0 % |
| Réf. C16 synth. n=96 | 99,0 % | 1,04 % | — |

### 4.2 Par environnement (après résolution)

| Environnement | n | Acc. | Silencieux | Commentaire |
|---|---|---|---|---|
| FCC réel | 2 | 100 % total | 0 % | Génération nulle (contexte 2048 dépassé ~2119 tokens) ; `fill_unique_strong_total` récupère le total ; marchand/date/lignes = 0 |
| HF artificiel | 12 | 91,7 % | **8,3 %** (1/12) | Lignes/marchand forts ; 1 erreur BAR vs SUMME |
| Lab démo | 3 | 100 % | 0 % | Contrôle structurel |
| Retail réel propriétaire | 0 | — | — | Non acquis |

### 4.3 Contribution des mécanismes complémentaires

| Effet | n |
|---|---|
| Abstention → correct | 2 (FCC) |
| Correct préservé | 14 |
| Silencieux restant | 1 (`hf_synrec_010`) |
| Correct dégradé | **0** |

### 4.4 Écarts de transfert

- **Se transfère :** totaux sur reçus courts EN ; résolution `fill_unique_strong` ; non-dégradation des corrects ; associations de lignes sur HF.
- **Dégradation limitée :** exactitude globale vs C16 (94 % vs 99 %) ; silencieux ↑.
- **Dégradation importante :** documents longs (FCC) — **limite de contexte**, pas seulement sémantique ; champs hors total sur FCC.
- **Enrichissement nécessaire :** tender/espèces (`BAR`/`RUECKGELD`) vs total d’achat ; catégorie t0398 (total partiel / weak vs payable).
- **Sous-évalué :** taxes différenciées, remises, acomptes, remboursements, relations à l’échelle document réel retail.

Détail : `C17_TRANSFER_CAPABILITY_MAP.json`, `C17_INFO_DIFFERENTIATED.json`.

---

## 5. Erreur résiduelle t0398

**Nature primaire :** insuffisance d’**attribution de rôle** / lexique (`Total partiel` → `weak_total` au lieu de `subtotal`), avec échec secondaire de **politique de résolution** (pas de bascule weak→unique strong ; abstention conflictuelle exige ≥2 strong) et erreur d’**interprétation générative** (1053,60 vs gold 1209,21 « Reste à payer »).

**Catégorie générale :** totaux intermédiaires / « Total* » vs montant payable — **pertinente pour documents réels**, non limitée à une bizarrerie C10.

**Non corrigée en C17** (gel C16).

---

## 6. Qualification Android (Motorola Moto G24 Power)

Appareil : `ZT322P23HJ` / fogorow — USB connecté (alimenté).

Pipeline **sur appareil** :

1. Acquisition texte (fichiers poussés)  
2. Inférence `llama-cli` aarch64 + GGUF Qwen3-4B Q4  
3. Résolution NDK `c17_resolve` (sous-ensemble portable aligné C16 ; **pas** le Python complet)  
4. Collecte mesures via ADB (PC = orchestration uniquement)

Ressources : `tooling/c17_android_composite.py`, binaire `c17_resolve_android`, résultats `C17_ANDROID_COMPOSITE.json`.

| Mesure | Valeur |
|---|---|
| n documents (lab+HF) | 6 |
| Totaux base / on-dev resolve / C16-Python parity | **6/6 correct** chacun |
| Latence gen moyenne | **~233 s**/doc (PC transfert ~40 s) |
| Latence resolve on-device | **~0,1 s** |
| Batterie | 56 % → 54 % (USB) |
| Température | 25 °C → 31 °C |
| Stockage lab | ~8,3 Go (`models` ~8 Go) |
| Énergie autonome | **non mesurée** (USB powered) |

**Limites :** NDK resolve ≠ parité absolue Python C16 ; FCC non rejoués on-device ; pas de campagne thermique prolongée ; pas de profil énergétique hors USB.

---

## 7. Trajectoire statistique et commerciale

- Seuils inchangés : ≥90 % exactitude ; ≤1 % silencieux.  
- Hors C10 n=17 : silencieux **5,9 %** — **insuffisant** pour démontrer ≤1 %.  
- Références binomiales : 299 (0 erreur) / 473 (1 erreur) documents **indépendants**.  
- Commercial : stack lab exploitable expérimentalement ; **réserve Qwen3 préentraînement** maintenue ; FCC ≠ licence produit ; retail propriétaire requis.

Fichiers : `C17_STATS_TRAJECTORY.json`, `C17_LEGAL_COMMERCIAL_REGISTRY.json`.

---

## 8. Questions de clôture

1. **t0398 :** rôle/lexique (`Total partiel` mal classé) + politique resolve + erreur générative ; catégorie générale payable vs total partiel.  
2. **Obstacles levés :** corpus hors C10 (FCC+HF+démos) avec registre de droits ; composite Android exécutable.  
3. **Documents acquis/évalués :** 2 FCC réels, 12 HF artificiels, 3 démos ; **0** retail propriétaire.  
4. **Comportement hors C10 :** totaux souvent OK après resolve ; silencieux ↑ ; échec gen sur longs FCC (contexte).  
5. **Transferts corrects :** totaux reçus courts ; resolve fill-strong ; préservation des corrects ; lignes HF.  
6. **Enrichissements :** tender vs SUMME ; totaux partiels (t0398) ; contexte documents longs ; rôles fiscaux/acomptes/remboursements.  
7. **Mécanismes complémentaires :** bénéfices préservés (2 recovers, 0 dégradation) ; n’éliminent pas le silencieux tender.  
8. **Android composite :** oui pour gen+resolve NDK sur 6 docs hors ligne ; sous-ensemble resolve documenté.  
9. **PC vs Android :** mêmes verdicts totaux sur le sous-ensemble commun ; Android ~6× plus lent ; USB ≠ autonomie.  
10. **Sous-qualifiés :** taxes/remises/acomptes/soldes/remboursements/relations document complet sur réel retail.  
11. **Fiabilité démontrée :** C16 synthétique ~99 % / ~1 % silencieux ; hors C10 **indicatif** 94 % / 5,9 % (n faible, mixte).  
12. **Trajectoire :** pack retail propriétaire → enrichissements localisés si besoin → montée vers 299–473 docs indépendants + revue Qwen3.  
13. **Décisions propriétaire :** fournir/autoriser corpus retail textuel ; éventuel achat dataset ; revue juridique Qwen3 ; **pas** d’intégration produit dans ce cycle.  
14. **Orientation :** **B maintenue** — poursuivre la recherche ; transfert prometteur mais **non démontré** sur transactions retail Inventory ; obstacle documentaire/juridique dominant vs rupture technologique.

---

## 9. Conclusions séparées

| Axe | Verdict |
|---|---|
| Maturité technologique | **Favorable sous réserves** — composite C16 reproductible ; Android exécutable |
| Généralisation documentaire réelle | **Partielle** — OK artificiel/démo ; FCC total-only via resolve ; **retail réel absent** |
| Maturité informationnelle | **Inégale** — totaux/lignes courts OK ; tender/partiel/taxes/acomptes insuffisants |
| Qualification physique Android | **Partielle positive** — pipeline local observé ; énergie autonome et parité resolve complète non closes |
| Suffisance statistique | **Non** pour ≤1 % silencieux hors C10 |
| Viabilité commerciale | **Trajectoire crédible, non qualifiée** — réserve préentraînement + corpus |
| Poursuite recherche | **Justifiée** — priorité corpus réel autorisé, puis enrichissements ciblés |

Distinctions : insuffisance **technologique localisée** (tender, partiel, ctx) ≠ obstacle **documentaire/juridique** (retail) ≠ limite **expérimentale** (USB, n Android).

---

## 10. Livrables

- `results_c17/c16_frozen_ref/`  
- `C17_T0398_CHARACTERIZATION.json`  
- `C17_SOURCES_RIGHTS_REGISTRY.json` + corpus `corpus_outside_c10/`  
- `C17_TRANSFER_*.json` + `C17_TRANSFER_CAPABILITY_MAP.json`  
- `C17_INFO_DIFFERENTIATED.json`  
- `C17_ANDROID_COMPOSITE.json` + `tooling/c17_android_composite.py` + `c17_resolve_android.c`  
- `C17_STATS_TRAJECTORY.json`  
- `C17_LEGAL_COMMERCIAL_REGISTRY.json`  
- `C17_OWNER_REQUEST_REAL_DOCS.md`  
- Ce rapport

---

**Fin du mandat C17.** Attendre la décision du propriétaire avant tout nouveau cycle ou engagement Inventory V5.
