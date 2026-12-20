# Patrimoine expérimental V5 — point d'entrée

**Statut : patrimoine de recherche, sans autorité normative.** La V5 est hors du périmètre du cycle courant (Inventory 4.1, voir [`../INDEX.md`](../INDEX.md) §6). Aucun document de ce dossier n'est une exigence, une autorisation de développement ou une décision d'architecture. La sélection technologique V5-02 est **suspendue** depuis C2 et ne doit pas être rouverte sans décision du propriétaire. Orientation consignée la plus récente (C16) : « B — poursuite recherche, sans intégration produit ».

Pour comprendre le patrimoine :

- le bilan de l'ensemble est dans [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md) (audit rétrospectif) ;
- son état de conservation est dans [V5-REF-02](v5-ref-02-conservation-patrimoine-experimental.md) ;
- sa sécurisation effective (versionnement, sauvegarde chiffrée, restauration vérifiée) est dans [V5-REF-02-C1](v5-ref-02-c1-securisation-versionnement-patrimoine-experimental.md) ;
- la qualification matérielle Windows (CPU, GPU Vulkan, résidence, modèles) est dans [V5-REF-03](v5-ref-03-qualification-materielle-windows.md) ; ses mesures brutes résident dans le laboratoire, `results_ref03/`, inventoriées (`_conservation/MANIFEST_SHA256_REF03.tsv`) et versionnées localement par V5-REF-04-C1 ;
- la vision computationnelle et informationnelle (fidélité, écarts et incertitudes, délégation des ressources, asynchronisme, intervention humaine, cadre d'évaluation) est dans [V5-REF-04](v5-ref-04-consolidation-vision-computationnelle-informationnelle.md). Elle est formalisée au §12 bis du Blueprint V5 ;
- la requalification stricte des résultats (méthodes de notation historiques, renotation au cent près, erreurs silencieuses, protocole d'acceptabilité) et la sécurisation des acquis V5-REF-03 à V5-REF-04-C1 sont dans [V5-REF-04-C1](v5-ref-04-c1-requalification-metrique-securisation.md). Résultats : laboratoire, `results_ref04c1/`.
- la conception fonctionnelle initiale du cinquième espace est dans [V5-REF-05](v5-ref-05-conception-fonctionnelle-cinquieme-espace.md). Elle est conservée comme trace ; sa forme hybride (projection des biens) est remplacée ;
- la conception consolidée d'Analyse est dans [V5-REF-05-C1](v5-ref-05-c1-consolidation-analyse-parcours-documentaires.md). Elle porte les décisions du propriétaire : arborescence propre, identité commune des biens, conditions d'appartenance, réception par partage Android, transition depuis Biens. Elle porte aussi les parcours documentaires, l'exploitation des dépenses et la matrice des arbitrages A1 à A21, dont six restaient alors bloquants pour la conception technique. Conservée comme trace ;
- la clôture de la conception fonctionnelle d'Analyse est dans [V5-REF-05-C2](v5-ref-05-c2-arbitrages-finaux-cloture-conception-analyse.md) : appartenance automatique à l'association d'une facture, « À classer » et « À traiter », reprise des informations préexistantes, historique des acquisitions des biens retirés, matrice finale A1 à A21, avec deux arbitrages résiduels R1 et R2. Conservée comme trace ; son « À classer » propre à Analyse est remplacé ;
- la consolidation Git et la publication du patrimoine V5 admissible (périmètre, contrôles de confidentialité, commits, preuves de publication, réserves) sont dans [V5-REF-06](v5-ref-06-consolidation-versionnement-publication.md) ;
- la conception fonctionnelle finale d'Analyse est dans [V5-REF-06-C1](v5-ref-06-c1-harmonisation-structurelle-analyse-publication.md), avec la publication de V5-REF-05-C2 et de cette clôture. Elle établit :
  - l'identité et la position communes des biens dans Biens et Analyse ;
  - la représentation sélective avec les seuls ancêtres nécessaires ;
  - l'organisation propre des éléments immatériels ;
  - la qualification documentaire (R1 clos) et la commande « Terminer » (R2 clos) ;
  - une reprise sans fusion présumée.

  Aucun arbitrage résiduel ;
- la conception technique d'Analyse est dans [V5-REF-07](v5-ref-07-conception-technique-analyse.md). Elle couvre :
  - les fondations qualifiées dans le dépôt ;
  - l'espace SQL `analysis` et la projection calculée des biens ;
  - le modèle des acquisitions et le patrimoine documentaire partagé ;
  - la migration au schéma 26 et la reprise ;
  - la sauvegarde (données 11), la réception Android et la continuité Windows ;
  - les étapes d'implémentation E0 à E8.

  Verdict : prête sous réserves techniques identifiées. Non publiée à sa livraison ; versionnée et publiée par la clôture officielle de V4 (19 décembre 2026), qui lève RT1 et satisfait E0 pour le versionnement ;
- les réserves héritées de V4 et 4.1 sont suivies dans [`v5-suivi-consolidation.md`](v5-suivi-consolidation.md). La référence technique de départ de l'implémentation est l'étiquette Git `v5-base`.

**Implémentation V5.** Les rapports des mandats d'implémentation (`V5-DEV-nn`) et de consolidation (`V5-CONS-nn`) sont rangés dans ce dossier. Contrairement au patrimoine expérimental, ils décrivent le code du produit ; registre : [`../INDEX.md`](../INDEX.md) §6.8.

- [V5-DEV-01](v5-dev-01-fondations-informationnelles-documents-migration.md) — étape E1 : schéma 26, documents partagés, acquisitions, migration transactionnelle, sauvegarde données 11. Aucun parcours exposé ; non installé.
- [V5-DEV-02](v5-dev-02-domaine-analyse-reprise-acquisitions.md) — étape E2 : règles d'Analyse en Dart pur (appartenance, agrégation, doublons, intégrité), opérations du moteur, reprise journalisée des acquisitions, continuité S-12. Aucun parcours exposé ; non installé.
- [V5-DEV-03](v5-dev-03-integration-structurelle-analyse.md) — étape E3 : Analyse cinquième destination, en lecture, sur le socle arborescent commun ; projection sélective, agrégats et états, consultation des acquisitions, historique, actualisation sans redémarrage. Captures d'environnement de test dans `_v5-dev-03/` ; non installé.
- [V5-DEV-04](v5-dev-04-parcours-acquisition-patrimoine-documentaire.md) — étape E4 : fiche d'acquisition (création, modification, correction), commande « Analyse » du balayage des biens, qualification, association et dissociation des documents, « À traiter » espace de traitement, conservation des originaux, achat d'À acheter écrit dans Analyse, conséquences affichées avant toute suppression. Captures d'environnement de test dans `_v5-dev-04/` ; non installé.
- [V5-DEV-05](v5-dev-05-organisation-structurelle-analyse-patrimoine-immateriel.md) — étape E5 : organisation propre d'Analyse, « Services » au premier besoin, rattachement aux biens, continuité bidirectionnelle, indicateur d'acquisition dans Biens, terminaison et suppression avec conservation des documents. Captures d'environnement de test dans `_v5-dev-05/` ; non installé.
- [V5-CONS-01](v5-cons-01-securisation-donnees-premiere-livraison-android.md) — sécurisation du patrimoine réel, qualification de la migration 25 → 26 et de la reprise sur copie, première installation cumulative `versionCode` 14222. Réception utilisateur en attente ; E6 non engagée.
- [V5-CONS-02](v5-cons-02-reconciliation-reserves-preparation-reception.md) — réconciliation des réserves depuis la clôture de V4. Réception d’Analyse chargé reportée après l’aide et une qualification développeur. Aucune correction engagée.
- [V5-CONS-03](v5-cons-03-consolidation-technique-documentaire.md) — aide, référentiel, contrôles de migration et dettes ciblées. Non compilé ni installé. Qualification physique préparée, non engagée.
- [V5-CONS-04](v5-cons-04-continuite-chromatique-demarrage.md) — continuité chromatique au démarrage : splash, logo et chargement selon l’harmonie du dernier profil actif. Non compilé ni installé.
- [V5-CONS-05](v5-cons-05-identite-scoopinventorybox.md) — identité ScoopInventoryBox : cube isométrique, viseur, animation de chargement. Non compilé ni installé à la livraison du code.
- [V5-CONS-06](v5-cons-06-continuite-visuelle-demarrage.md) — continuité visuelle du démarrage : splash natif sans logo final, animation Flutter dès l’entrée. Installé 14224.
- [V5-CONS-07](v5-cons-07-simplification-demarrage.md) — simplification du démarrage : pose finale dès le splash natif, sans animation. Installé 14230.
- [V5-CONS-08](v5-cons-08-harmonisation-proportions-rendu-natif.md) — proportions et rendu natif : zone sûre splash, logo plus sobre, lanceur moins occupant. Installé 14234 ; cold start 14234 non observé.
- [V5-CONS-09](v5-cons-09-presentation-matricielle-harmonies.md) — grille compacte des harmonies dans Apparence. Installé 14235 ; grille non observée sur appareil.
- [V5-CONS-09-C1](v5-cons-09-c1-correction-graphique-harmonies.md) — fond dominant, trois cercles, noms sans troncature, quatre colonnes. Installé 14236 ; observé sur Motorola.
- [V5-CONS-10](v5-cons-10-gestion-assistee-sauvegardes.md) — gestion assistée des sauvegardes : état de protection, dossier dédié, export des profils existants. Compilé, non installé.
- [V5-CONS-11](v5-cons-11-structures-initiales-pedagogiques.md) — structures initiales pédagogiques : arbres distincts Biens et Stock, éléments simples, inventaires existants inchangés. Suite complète réussie ; installé ensuite en 14238 après réinitialisation autorisée.
- [V5-CONS-12](v5-cons-12-rappels-ergonomie-tactile.md) — configuration assistée des rappels et ergonomie tactile de l’arborescence. Suite complète réussie ; installé 14239 ; aperçu et rangées observés sur Motorola.
- [V5-CONS-13](v5-cons-13-qualification-physique-patrimoine-isole.md) — qualification physique sur patrimoine isolé. Mandat reçu comme V5-CONS-04. Appareil déjà en 14239 ; Analyse chargé observé ; Domestique conservé ; réception non acquise.

## 1. Où se trouve le patrimoine

| Élément | Emplacement | État au 2026-12-19 |
|---|---|---|
| Rapports V5 | `docs/rapport-v5/` (branche `main`) | 28 rapports de recherche et d'expérimentation, publiés sur `origin/main` (commit `b6934d3`, dépôt public). V5-REF-01 à V5-REF-05-C1 et ce point d'entrée sont **publiés** sur `origin/main` depuis V5-REF-06 ([rapport](v5-ref-06-consolidation-versionnement-publication.md)) ; V5-REF-05-C2 et V5-REF-06-C1 le sont depuis V5-REF-06-C1 ; V5-REF-07 et le registre de suivi, depuis la clôture de V4 (étiquette `v5-base`). Dans C21, un nom de personne est occulté depuis le commit `610ce05`, désormais publié, mais il **subsiste dans l'historique publié** (commit `b6934d3` et antérieurs) |
| Vision V5 | [`../Inventory-V5-Blueprint.md`](../Inventory-V5-Blueprint.md) | Prospectif, non mandaté. Principes computationnels et informationnels au §12 bis (V5-REF-04 ; mesure stricte V5-REF-04-C1). Conception fonctionnelle d'Analyse close (V5-REF-06-C1), sans arbitrage résiduel ; conception technique établie (V5-REF-07), implémentation soumise à mandat |
| Laboratoire | Worktree `Inventory-v5-01`, branche locale `experiment/v5-01` @ `082794e`, dossier `experiments/v5_01_lab/` | **Versionné localement** (5 commits V5-REF-02-C1, puis 2 commits V5-REF-04-C1 : résultats V5-REF-03 et renotation stricte ; 3 955 fichiers suivis sous `experiments/`), exclusions actives (`experiments/.gitignore`). **Jamais poussé ; non publiable en l'état** : `tooling/c21_annotate.py` contient des données tirées de documents restreints |
| Sauvegarde indépendante | Clé USB Lexar 32 Go (FAT32), dossier `Inventory-V5-sauvegarde-20261219/` | Archive chiffrée (GnuPG, AES-256), 3 volumes, 11,6 Go : 7 108 fichiers (T1, T2, T3 utiles, T4, manifestes, rapports V5, bundle Git), plus un bundle complémentaire. Complément 2 (V5-REF-04-C1) : archive chiffrée de 374 Mo (résultats V5-REF-03 et V5-REF-04-C1, moteurs llama.cpp, documents V5, bundles incrémentaux du laboratoire et de `main`). **Restaurations vérifiées** le 2026-12-19. Phrase secrète unique, détenue par le propriétaire seul |
| Manifestes de conservation | `experiments/_conservation/` du même worktree | Inventaire SHA-256, classement, correspondances, ressources externes, liste blanche, vérification d'intégrité ; manifestes restreints non versionnés, mais inclus dans la sauvegarde. Compléments V5-REF-03 (`MANIFEST_SHA256_REF03.tsv`) et V5-REF-04-C1 (`MANIFEST_SHA256_REF04C1.tsv`, complément restreint), versionnés localement par V5-REF-04-C1 |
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
| Configurations d'exécution V5-REF-03 (CPU, GPU Vulkan, résidence) | `results_ref03/REFERENCE_CONFIGS.md` ; build Vulkan `b13083` | Empreintes au complément `MANIFEST_SHA256_REF03.tsv` (2026-12-19). Les sorties varient selon la configuration : une référence gelée par configuration est nécessaire |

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
  - accélération GPU, hors Windows (mesurée sous Windows par V5-REF-03) ;
  - serveur résident sur Android (mesuré sous Windows par V5-REF-03) ;
  - corpus du propriétaire ;
  - mesure énergétique.

## 5. Limites à garder en tête

- Les meilleurs résultats sont obtenus sur des données **synthétiques**. Les échantillons réels qualifiés sont très petits, et les références des documents réels ont évolué sans trace par unité entre C2 et C4 (registre des écarts de V5-REF-02).
- Aucun cycle n'a figé son environnement Python. Les scripts sont antérieurs à leurs résultats, mais seuls ceux de C14 à C16 sont épinglés.
- Les documents réels (ATI, FCC) et leurs dérivés sont **restreints** : usage local d'évaluation, ni redistribution, ni envoi à des services externes, ni entraînement. Ils ne doivent figurer dans aucun dépôt public.
- Les rapports historiques ne se réécrivent pas. Leurs écarts avec les preuves primaires sont consignés dans V5-REF-02.
- Les scripts historiques tolèrent un écart de 0,06 $ ou 0,08 $ sur les montants, sans que les rapports l'énoncent (constat V5-REF-04). La renotation stricte de V5-REF-04-C1 ne trouve aucun écart dans cette zone : sur ce patrimoine, les exactitudes historiques des totaux sont aussi strictes. En revanche, les taux « silencieux » de C4 à C10 incluent des erreurs émises avec un statut de faible confiance ; la mesure stricte les distingue.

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
5. Pour un cycle expérimental C22, réunir les conditions préalables recensées par V5-REF-04, §8, en premier lieu un corpus documentaire indépendant.
