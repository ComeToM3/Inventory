# Patrimoine expérimental V5 — point d'entrée

**Statut : patrimoine de recherche, sans autorité normative.** La V5 est hors du périmètre du cycle courant (Inventory 4.1, voir [`../INDEX.md`](../INDEX.md) §6). Aucun document de ce dossier n'est une exigence, une autorisation de développement ou une décision d'architecture. La sélection technologique V5-02 est **suspendue** depuis C2 et ne doit pas être rouverte sans décision du propriétaire. Orientation consignée la plus récente (C16) : « B — poursuite recherche, sans intégration produit ».

Pour comprendre le patrimoine :

- le bilan de l'ensemble est dans [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md) (audit rétrospectif) ;
- son état de conservation est dans [V5-REF-02](v5-ref-02-conservation-patrimoine-experimental.md) ;
- sa sécurisation effective (versionnement, sauvegarde chiffrée, restauration vérifiée) est dans [V5-REF-02-C1](v5-ref-02-c1-securisation-versionnement-patrimoine-experimental.md).

## 1. Où se trouve le patrimoine

| Élément | Emplacement | État au 2026-12-19 |
|---|---|---|
| Rapports V5 | `docs/rapport-v5/` (branche `main`) | 28 rapports de recherche et d'expérimentation, publiés sur `origin/main` (commit `b6934d3`, dépôt public). Dans C21, un nom de personne est occulté depuis le commit local `610ce05`, mais il subsiste dans l'historique publié. V5-REF-01, V5-REF-02, V5-REF-02-C1 et ce point d'entrée sont commités localement, **non poussés** |
| Vision V5 | [`../Inventory-V5-Blueprint.md`](../Inventory-V5-Blueprint.md) | Prospectif, non mandaté |
| Laboratoire | Worktree `Inventory-v5-01`, branche locale `experiment/v5-01` @ `45df5b3`, dossier `experiments/v5_01_lab/` | **Versionné localement** (5 commits V5-REF-02-C1, 3 032 fichiers suivis), exclusions actives (`experiments/.gitignore`). **Jamais poussé ; non publiable en l'état** : `tooling/c21_annotate.py` contient des données tirées de documents restreints |
| Sauvegarde indépendante | Clé USB Lexar 32 Go (FAT32), dossier `Inventory-V5-sauvegarde-20261219/` | Archive chiffrée (GnuPG, AES-256), 3 volumes, 11,6 Go : 7 108 fichiers (T1, T2, T3 utiles, T4, manifestes, rapports V5, bundle Git), plus un bundle complémentaire. **Restauration vérifiée** le 2026-12-19. Phrase secrète détenue par le propriétaire seul |
| Manifestes de conservation | `experiments/_conservation/` du même worktree | Inventaire SHA-256, classement, correspondances, ressources externes, liste blanche, vérification d'intégrité ; manifestes restreints non versionnés, mais inclus dans la sauvegarde |
| Cache des modèles Hugging Face | `%USERPROFILE%\.cache\huggingface\hub` (environ 17 Go) | Hors dépôts et hors sauvegarde ; révisions consignées |

`verification-consolidation-composantes-v4.md` est rangé dans ce dossier, mais il concerne la V4, pas la V5.

## 2. Rapports et apports par cycle

Le détail se trouve dans V5-REF-01, §2 (chronologie) et §3 (matrice comparative).

| Phase | Rapports | Apport retenu |
|---|---|---|
| Cadrage (7 déc.) | V5-00, V5-00-C1, V5-00-C2, V5-00-C3 | Faisabilité sous réserves ; qualification juridique des chaînes ; versions figées (LiteRT 1.4.2, Tesseract4Android 4.9.0, PdfBox-Android 2.0.27.0) |
| Pertinence sur appareil (7 déc.) | V5-01, V5-01-C1, V5-02 | Vision, OCR et PDF exécutés hors ligne ; recentrage sur le PDF texte ; proposition V5-02 soumise, puis suspendue |
| Moteur à règles sur documents réels (7-8 déc.) | C2 à C8 | La généralisation n'est pas démontrée (C5 : 59,1 % d'exactitude, 37,1 % d'erreurs silencieuses sur 391 totaux) ; le montant juste est présent dans le texte extrait, c'est l'attribution des rôles qui plafonne (C7) |
| Données synthétiques maîtrisées (8 déc.) | C9, C10 | La diversité des données est le premier levier ; aucun transfert démontré vers le réel |
| Modèles génératifs locaux (8-9 déc.) | C11, C12, C12-R, C13 | Premières inférences sur Android (Q4) ; contraintes de licence (Qwen2.5-3B non commercial) |
| Composite génératif et déterministe (9 déc.) | C14, C15, C16 | Référence C16 : 99,0 % d'exactitude, 1,04 % d'erreurs silencieuses sur 96 documents indépendants **synthétiques** |
| Transfert et qualification réelle (9-10 déc.) | C17 à C21 | Petits échantillons réels (2 FCC ; 8 ATI) ; autonomie de 75 % sur 8 documents en C21, avec une circularité reconnue. C21 est le dernier cycle |

## 3. Configurations de référence conservées

| Configuration | Où | Intégrité (2026-12-18) |
|---|---|---|
| Moteur C1 | `lib/document_intelligence/baseline_c1/`, épinglé par `ENGINE_SHA256.txt` | Conforme à l'épinglage |
| Moteur C3 | épinglé par `ENGINE_C3_SHA256.txt` | **Perdu** : `engine.dart` et `money.dart` ont été écrasés par C4 ; les résultats C3 sont conservés |
| Moteur C4 figé (référence de C5) | `lib/document_intelligence/frozen_c4/`, `C5_ENGINE_C4_PIN.txt`, `C5_ENGINE_PIN.json` | Conforme |
| Référence composite C16 (Qwen3-4B Q4 + résolution C16, graine 20261216) | `results_c17/c16_frozen_ref/` (`C16_FROZEN_CONFIG.json`, `SHA256SUMS.txt`) | Conforme : scripts C14 à C16, modèle et synthèse |
| Moteur llama.cpp | archives `b13083` Android arm64 et Windows CPU x64 | Empreintes consignées |

## 4. Approches remplacées, abandonnées ou reportées

- **Remplacées :**
  - le plan E1 à E7 de V5-00, partiellement obsolète selon V5-00-C3 ;
  - le moteur à règles C1 à C4, remplacé comme référence par le composite C14 à C18.
- **Abandonnées en cours de cycle :**
  - fine-tuning partiel de MiniLM (C10) ;
  - Phi-3.5 en fp32 sur PC (C12) ;
  - Llama-3.2-1B (C12, accès restreint).
- **Reportées, non abandonnées :** vision, OCR, extraction d'images, PdfRenderer.
- **Envisagées, non engagées :**
  - V5-03 ;
  - accélération GPU ;
  - serveur résident sur Android ;
  - corpus du propriétaire ;
  - mesure énergétique.

## 5. Limites à garder en tête

- Les meilleurs résultats sont obtenus sur des données **synthétiques**. Les échantillons réels qualifiés sont très petits, et les références des documents réels ont évolué sans trace par unité entre C2 et C4 (registre des écarts de V5-REF-02).
- Aucun cycle n'a figé son environnement Python. Les scripts sont antérieurs à leurs résultats, mais seuls ceux de C14 à C16 sont épinglés.
- Les documents réels (ATI, FCC) et leurs dérivés sont **restreints** : usage local d'évaluation, ni redistribution, ni envoi à des services externes, ni entraînement. Ils ne doivent figurer dans aucun dépôt public.
- Les rapports historiques ne se réécrivent pas. Leurs écarts avec les preuves primaires sont consignés dans V5-REF-02.

## 6. Conditions d'une reprise éventuelle

Une reprise exige une **décision explicite du propriétaire**. Ce point d'entrée ne l'autorise pas. Avant toute reprise :

1. Vérifier l'intégrité avec `python experiments/_conservation/verify_integrity.py --restricted`, depuis le worktree du laboratoire. Si le worktree est perdu, restaurer depuis la clé USB en suivant `00_RESTAURATION.md` puis `00_RESTAURATION-complement-1.md`, qui se trouvent en clair à côté de l'archive. La phrase secrète du propriétaire est nécessaire.
2. Reconstituer l'environnement décrit dans `experiments/_conservation/EXTERNAL_RESOURCES.md` :
   - versions Python constatées ;
   - modèles aux révisions consignées ;
   - `pdfbox-app-2.0.27.jar` à réacquérir ;
   - appareil Android pour les cycles embarqués.
3. Repartir de la référence C16 figée et des résultats C17 à C21, en tenant compte des réserves de V5-REF-01, §10 et §12.
4. Respecter les restrictions des corpus réels et les réserves de licence (Qwen2.5-3B non commercial ; données de pré-entraînement des modèles).
