# V5-REF-06-C1 — Harmonisation structurelle d'Analyse, clôture fonctionnelle et publication

| | |
|---|---|
| **Mandat** | V5-REF-06-C1 |
| **Date** | 19 décembre 2026 |
| **Précédents** | [V5-REF-05](v5-ref-05-conception-fonctionnelle-cinquieme-espace.md), [V5-REF-05-C1](v5-ref-05-c1-consolidation-analyse-parcours-documentaires.md), [V5-REF-05-C2](v5-ref-05-c2-arbitrages-finaux-cloture-conception-analyse.md), [V5-REF-06](v5-ref-06-consolidation-versionnement-publication.md), tous conservés comme traces historiques |
| **Nature** | Clôture fonctionnelle et publication. **[D]** marque une décision du propriétaire (ce mandat ou les précédents) ; **[E]** une disposition établie ; **[C]** une conclusion tirée des décisions, sans nouvel arbitrage ; **[T]** une modalité de conception technique |
| **Hors périmètre respecté** | Aucune modification du produit, du modèle, du schéma ni de la sauvegarde. Aucune conception technique, aucune expérimentation. C22, V5-02 et V5-03 non engagés. Travaux 4.1 préservés. Aucune réécriture d'historique, aucune publication forcée, aucune fusion du laboratoire |

---

## 0. Synthèse

- **Position commune [D].** Un bien a **une identité et une position communes** à Biens et à Analyse. Le renommer ou le déplacer, depuis l'un ou l'autre espace, se répercute dans les deux, selon les règles de Biens.
- **Représentation sélective [D].** Analyse montre les biens admissibles et les seuls ancêtres nécessaires pour les représenter. C'est le principe de projection d'Actions (ACT-01, REL-03, ACT-06).
- **Organisation complémentaire [D].** Les éléments immatériels n'existent que dans Analyse. On les range dans des regroupements propres à Analyse, dont « Services » créé au besoin, ou sous un bien commun.
- **Classement temporaire [D][C].**
  - Un bien nouveau sans position va dans l'**« À classer » de Biens** (DON-05), qui apparaît dans Analyse comme tout ancêtre.
  - Un élément immatériel sans rattachement va dans **« Services »**.
  - L'« À classer » propre à Analyse, prévu par V5-REF-05-C2, devient sans objet.
  - **« À traiter »** ne sert plus qu'aux documents : réception, association, validation.
- **R1 clos [D].** Au moment d'ajouter un document dans la fiche Bien, l'utilisateur choisit « Facture ou reçu d'achat » ou « Autre document ». Une facture validée fait entrer le bien dans Analyse ; un autre document, non.
- **R2 clos [D].** « Terminer » fait passer un élément immatériel dans l'historique d'Analyse, avec ses acquisitions et ses justificatifs.
- **Reprise [D][C].**
  - Chaque acquisition établie est reprise séparément, avec sa provenance.
  - Aucune fusion n'est présumée et aucune dépense n'est comptée deux fois.
  - Les ambiguïtés sont signalées.
  - La reprise est idempotente et non destructive.
- **Verdict fonctionnel.** Conception fonctionnelle d'Analyse **close**, prête pour la conception technique après la clôture de 4.1. Aucun arbitrage résiduel.
- **Verdict de publication.** Satisfait (§10.4, §11).

---

## 1. Décisions intégrées

| N° | Décision [D] (V5-REF-06-C1) |
|---|---|
| C3-D1 | Un bien a une identité et une position communes dans Biens et Analyse ; aucun bien n'est dupliqué |
| C3-D2 | Renommage et déplacement se répercutent dans les deux espaces, quelle que soit leur origine, dans le respect des règles structurelles de Biens |
| C3-D3 | Analyse représente les biens admissibles et les ancêtres nécessaires. Les branches sans acquisition pertinente ne sont pas affichées. Les ancêtres ne deviennent pas des acquisitions |
| C3-D4 | Les informations d'acquisition restent exclusivement dans Analyse |
| C3-D5 | Les éléments immatériels n'existent que dans Analyse. On peut les ranger sous des regroupements propres ou les rattacher à un bien commun, sans modifier Biens |
| C3-D6 | Un bien commun ne peut pas recevoir une position incompatible avec les règles de Biens |
| C3-D7 | Un bien entre dans Analyse **à sa position commune**, sans classement supplémentaire. Un bien nouveau sans position utilise le mécanisme temporaire existant. Un élément propre à Analyse sans position utilise les mécanismes de cet espace. « À traiter » est réservé aux documents |
| C3-D8 | R1 : la qualification « Facture ou reçu d'achat » ou « Autre document » s'inscrit dans l'ajout documentaire existant, sans confirmation redondante. Seule une facture ou un reçu fait entrer le bien. Les documents historiques non qualifiés sont conservés et qualifiables plus tard. Aucune information financière dans la fiche Bien |
| C3-D9 | R2 : la commande « Terminer » s'applique aux éléments immatériels. Elle les retire de l'arborescence active, conserve acquisitions et justificatifs, et les répertorie dans l'historique |
| C3-D10 | Reprise : ne pas présumer l'unicité ; préserver les acquisitions distinctes ; ni double comptage, ni fusion injustifiée, ni perte, ni invention ; conserver la provenance ; signaler les ambiguïtés ; idempotente et non destructive |

Les décisions antérieures non visées restent applicables :
- nom « Analyse » ;
- appartenance automatique à l'association d'une facture ;
- saisie manuelle comme parcours à part entière ;
- indépendance envers le moteur V5 ;
- réception externe ;
- transition par la commande « Analyse » du balayage ;
- historique des biens retirés ;
- document unique partagé ;
- valeur actuelle propre à Biens ;
- aucune suppression implicite.

---

## 2. Dispositions remplacées

| Disposition | Source | Remplacée par |
|---|---|---|
| « Arborescence entièrement indépendante de celle de Biens » ; « position dans Analyse indépendante » ; « un déplacement dans un espace n'en provoque aucun dans l'autre » (pour les biens) | V5-REF-05-C1 D2, D4 ; Blueprint §4 (note C1), §7.1 | C3-D1 à C3-D3 |
| Biens déplaçables dans Analyse « sans effet dans Biens » ; biens rangés sous des regroupements propres | V5-REF-05-C1 §5, A3 | Déplacement répercuté ; un bien ne peut pas aller sous un regroupement propre (C3-D2, C3-D6) |
| Fiche d'acquisition : champ « position dans Analyse » pour un bien | V5-REF-05-C1 §6.1 ; V5-REF-05-C2 §5 | Un bien n'a qu'une position, celle de Biens. La fiche la montre en lecture ; le sélecteur existant reste disponible pour la modifier dans Biens |
| « À classer » propre à Analyse pour les éléments intégrés sans position | V5-REF-05-C2 C2-D7, §3.3, F3, F4, F9 | Biens nouveaux : « À classer » de Biens (DON-05). Éléments immatériels : « Services » (C3-D7) |
| Ajout automatique d'un bien existant dans « À classer » d'Analyse (facture depuis la fiche Bien, reprise) | V5-REF-05-C2 §4.2, §7 | Entrée à la position commune (C3-D7) |
| Au retrait d'un bien, ses enfants dans Analyse rejoignent son parent dans Analyse | V5-REF-05-C2 §6.3, F10 | Les éléments immatériels rattachés rejoignent « Services » (§3.6) |
| Fusion des anciens champs d'achat et d'un événement d'acquisition en une seule acquisition à montant incertain | V5-REF-05-C2 §7, règle 1 | Acquisitions distinctes, paire signalée, comptage unique jusqu'à résolution (§6) |
| R1 et R2 ouverts | V5-REF-05-C2 §10 | Clos (C3-D8, C3-D9) |
| Exemple d'arborescence indépendante | Blueprint §7.1 (version C1) | Exemple à position commune (§3.2) |

**À noter.** Pour les biens, la position commune rétablit le **principe** de la projection validée par le Blueprint d'origine (« à l'emplacement d'origine, avec les ancêtres nécessaires »). Elle y ajoute l'organisation propre des éléments immatériels, qui exigeait une identité propre (V5-REF-05).

---

## 3. Conception fonctionnelle finale

### 3.1 Contenu d'Analyse

| Élément | Identité | Position | Commandes dans Analyse |
|---|---|---|---|
| **Bien admissible** (bien simple ou contenant, avec au moins une acquisition) | Commune avec Biens | Commune avec Biens | Renommer et déplacer, répercutés dans Biens selon ses règles ; fiche d'acquisition ; sous-ligne |
| **Ancêtre structurel** (emplacement ou contenant de Biens nécessaire à la représentation) | Celle de Biens | Celle de Biens | Repli et dépli, compactage (ARB-05, ACT-06). Ni renommage ni suppression depuis Analyse, comme les branches d'Actions [C] |
| **Bien sans acquisition portant un élément immatériel** | Commune | Commune | Affiché comme ancêtre nécessaire. **Ce n'est pas une acquisition** (C3-D3) |
| **Regroupement propre** (« Logiciels », « Services ») | Propre à Analyse | Racine d'Analyse ou autre regroupement propre [C] | Grammaire complète : créer, renommer, déplacer, supprimer s'il est vide |
| **Élément immatériel** | Propre | Sous un regroupement propre, sous un bien commun, ou à la racine d'Analyse | Renommer, déplacer, Terminer, Supprimer ; fiche |
| **« À traiter »** | Système | Tête d'Analyse, visible s'il n'est pas vide (convention DON-05) | Documents à associer ou à valider ; propositions V5 |

### 3.2 Exemple

```text
BIENS                                    ANALYSE
Inventaire              5 450 $          Analyse                          7 940 $
├─ Atelier              4 000 $          ├─ À traiter (2)
│  └─ Armoire           4 000 $          ├─ Atelier › Armoire             5 000 $
│     ├─ Appareil       2 500 $          │  ├─ Appareil                   3 200 $
│     ├─ Objectif       1 500 $          │  └─ Objectif                   1 800 $
│     └─ Trépied           — $           ├─ Bureau                        2 740 $
├─ Bureau               1 450 $          │  └─ Ordinateur                 2 740 $
│  ├─ Ordinateur        1 450 $          │     └─ Suite bureautique         540 $
│  └─ Lampe                — $           └─ Services                        200 $
└─ Cuisine                 — $              └─ Hébergement web              200 $
Valeur actuelle                          Dépense d'acquisition (coût total payé)
```

Le trépied, la lampe et la cuisine n'ont pas d'acquisition : ils n'apparaissent pas dans Analyse. « Atelier › Armoire » est compacté. La suite bureautique, rattachée à l'ordinateur, n'existe pas dans Biens.

### 3.3 Déplacements

| Déplacement | Règle |
|---|---|
| Bien déplacé dans Biens | Il bouge aussi dans Analyse, avec ses éléments immatériels rattachés |
| Bien déplacé dans Analyse (appui long, TAC-03) | Cibles admises : emplacements et contenants de Biens visibles dans Analyse, **selon les règles de Biens** (BIE-08, contenance, protections). Le déplacement s'applique dans Biens. Cible incompatible (regroupement propre, élément immatériel, racine d'Analyse) : dépôt refusé avec signal (MSG-01) [C] |
| Bien vers une destination de Biens non visible dans Analyse | Parcours complet : déplacement dans Biens, ou sélecteur de position de la fiche (IDN-04) [C] |
| Élément immatériel | Vers un regroupement propre, un bien commun visible ou la racine d'Analyse. Aucun effet sur Biens |
| Regroupement propre | Dans la structure propre d'Analyse (racine ou regroupements). Pas sous un emplacement de Biens [C] |

### 3.4 Appartenance et entrée

| Situation | Effet |
|---|---|
| Facture ou reçu associé et validé (fiche Bien, fiche d'acquisition, réception) | Entrée automatique **à la position commune** ; acquisition rattachée, même sans information ; aucun classement demandé |
| Fiche d'acquisition renseignée manuellement (transition depuis Biens) | Entrée à la position commune |
| « Autre document » | Consultable ; aucune entrée |
| Bien nouveau créé depuis Analyse (ligne de facture, proposition) | Création par le parcours existant de Biens, avec le sélecteur de position. À défaut de position : « À classer » de Biens (DON-05, « création indirecte »), visible dans Analyse |
| Élément immatériel sans rattachement pertinent | « Services », créé au besoin (convention ENV-06) |
| Moteur V5 indisponible ; informations incomplètes | Aucun effet sur l'appartenance |

### 3.5 Qualification documentaire (R1 clos)

- **Ajout.** Dans la section existante « Documents justificatifs », l'ajout propose deux entrées : « Facture ou reçu d'achat » et « Autre document ». Ce choix **est** l'ajout : il n'y a ni dialogue ni confirmation supplémentaires (C3-D8).
- **Validation.** La validation de la fiche Bien (FIC-01, BIE-06) vaut association validée. Une facture fait entrer le bien dans Analyse si ce n'est pas déjà fait.
- **Affichage.** Chaque document montre sa qualification dans la liste. Elle se modifie plus tard, depuis la fiche Bien ou la fiche d'acquisition.
- **Documents antérieurs.** Ils sont « non qualifiés », conservés, et deviennent qualifiables. Une qualification ultérieure en facture, une fois validée, fait entrer le bien.
- **Requalification inverse.** Requalifier une facture en « Autre document » vaut dissociation du justificatif : si plus rien n'établit l'appartenance, le bien sort d'Analyse après confirmation (§3.6).
- **Fiche Bien.** Aucun montant, aucune date d'acquisition, aucun fournisseur (C3-D4).

### 3.6 Retrait, terminaison, suppressions

| Opération | Portée | Effet |
|---|---|---|
| **Retrait** (vente, don, perte, bris) | Bien, depuis Biens (inchangé) | Historique de Biens. Sortie de l'arborescence active d'Analyse. Acquisitions et justificatifs dans l'**historique d'Analyse**. Éléments immatériels rattachés replacés dans « Services », avec signal ; rien n'est supprimé et le retrait n'est pas bloqué |
| **Terminer** (R2) | Élément immatériel, depuis le panneau de balayage d'Analyse | Sortie de l'arborescence active. Acquisitions et justificatifs dans l'historique d'Analyse, avec la date de fin. Dépenses toujours exploitables. Refusé s'il a des enfants, comme le retrait d'un bien non vide |
| **Dissociation documentaire** | Document | Document conservé (dans « À traiter » s'il n'a plus aucune association). Le bien sort d'Analyse seulement si plus rien n'établit son appartenance, après confirmation |
| **Suppression d'une acquisition** | Acquisition | Seule celle-ci est supprimée. Documents conservés sauf choix explicite |
| **Suppression définitive pour erreur** | Bien (Biens, inchangé) ou élément immatériel (Analyse) | L'élément et ses acquisitions sont supprimés, après avertissement. Justificatifs conservés dans « À traiter ». Éléments immatériels rattachés replacés dans « Services » |

Libellés : « Retirer » reste réservé aux biens (TAC-05 §4). Le panneau des éléments immatériels propose « Renommer · Terminer · Supprimer », sur le modèle du panneau des biens.

### 3.7 Historique d'Analyse

- **Ce qu'il répertorie :** les acquisitions des biens retirés et des éléments immatériels terminés.
- **Présentation :** un écran distinct de l'arborescence active, sur le modèle de l'historique de Biens (REC-02). Ce n'est pas un module spécialisé.
- **Dépenses :** les totaux cumulés et par période les incluent. Les agrégations de branche de l'arborescence active les excluent.

### 3.8 Agrégations

- **Selon la position commune.** Un ancêtre structurel agrège les dépenses de ses descendants : biens et éléments immatériels rattachés. Un regroupement propre agrège son contenu. La racine d'Analyse donne le total actif.
- **Règles reprises de V5-REF-05-C1 §9.2 et V5-REF-05-C2 :**
  - un document ou une acquisition n'est compté qu'une fois ;
  - le coût d'un élément vient de ses lignes ;
  - les frais non ventilés sont montrés à part ;
  - un montant absent n'est pas un 0 $ ;
  - un montant en devise étrangère n'est pas converti ;
  - la valeur actuelle reste propre à Biens.
- **Ancêtres.** Un ancêtre n'a pas de dépense propre ; il n'affiche que la somme de ses descendants (C3-D3).

### 3.9 Continuité documentaire

- **Quatre notions distinctes :** document source, informations d'acquisition, identité, position.
- **Effet de la position commune.** Les positions des biens ne sont plus que deux vues de la même position.
- **Document partagé.** Un même document reste consultable depuis chaque bien, acquisition ou élément associé, dans Biens comme dans Analyse.
- **Aucune suppression implicite.** Ni le renommage, ni le déplacement, ni la réorganisation ne touchent les documents ou les acquisitions.

---

## 4. Transition depuis Biens

La transition reste celle de V5-REF-05-C2 §5 : commande « Analyse » du balayage vers la gauche, fiche d'acquisition préremplie des seules informations établies, fiche existante si le bien est déjà présent, ouverture sans création. Un seul ajustement : la fiche ne propose plus de position dans Analyse. Elle montre le chemin commun en lecture [D].

---

## 5. Matrice actualisée des arbitrages

| N° | Objet | Statut | Suite |
|---|---|---|---|
| A1 | Nature d'Analyse | **D** : espace autonome ; position commune pour les biens (C3-D1) ; structure propre pour les éléments immatériels | — |
| A2 | Nom | **D** : Analyse | — |
| A3 | Organisation, déplacements | **D** : C3-D2, C3-D5, C3-D6. *Remplace* l'indépendance des biens (C1) | **T** : cibles de dépôt |
| A4 | « Services » | **D** : ordinaire, au besoin, convention ENV-06 | — |
| A5 | Document partagé | **D** | **T** : stockage, migration, sauvegarde |
| A6 | Conservation historique | **D** : biens retirés et éléments immatériels terminés | **T** : écran d'historique |
| A7 | Stock | **C** : hors Analyse ; lignes non représentées, comptées dans le total | — |
| A8 | Consultation interne | **D** pour le besoin ; moyen à qualifier ergonomiquement | **T** |
| A9 | Dates, actions sur les services | **C** : pas d'agenda, pas d'extension de DON-03 | — |
| A10 | Navigation, notifications | Qualification ergonomique (hors arbitrage fonctionnel) | **T** |
| A11 | Doublons | **C** : signaler, jamais fusionner | **T** |
| A12 | Taxes, frais | **C** : non ventilés sauf ventilation par le document | — |
| A13 | Récurrences, achats répétés | **C** ; homonymie renvoyée à OUV-09 (référentiel) | OUV-09 |
| A14 | Calendrier | **D** | — |
| A15 | Position d'entrée | **D** : position commune ; « À classer » de Biens pour un bien nouveau sans position ; « Services » pour un élément immatériel. *Remplace* l'« À classer » d'Analyse (C2) | — |
| A16 | Reprise | **D** : C3-D10 ; règles au §6 | **T** : procédure idempotente |
| A17 | Geste de transition | **D** | Ordre des slots : ergonomie |
| A18 | Sortie d'Analyse | **D** et **C** : §3.6 | — |
| A19 | Imbrication | **D** et **C** : biens selon les règles de Biens (C3-D6) ; structure propre libre pour les regroupements et les éléments immatériels | — |
| A20 | Devise | **C** : dollars canadiens ; pas de conversion automatique | — |
| A21 | Réception externe | **D** | **T** ; écran : ergonomie |
| R1 | Qualification documentaire | **D**, clos (C3-D8) | **T** : type de document |
| R2 | Terminaison des éléments immatériels | **D**, clos (C3-D9) | — |

**Aucun arbitrage fonctionnel résiduel.** Les questions restantes relèvent de la conception technique (**T**), de la qualification ergonomique, ou d'OUV-09, déjà ouvert dans le référentiel et hors V5.

---

## 6. Reprise des acquisitions préexistantes

| Source | Règle [D][C] |
|---|---|
| **Événement d'acquisition** depuis À acheter vers Biens (`purchase_events`, type « acquérir ») | **Une acquisition distincte par événement** : date, quantité, prix payé ou absent ; provenance « À acheter ». Bien actif : à sa position commune. Bien retiré : historique d'Analyse. Bien supprimé : non repris. Destination Stock ou abandon : non repris |
| **Anciens champs d'achat** d'un bien (`purchase_date`, `purchase_price_cents`, `purchase_place`), au moins un renseigné | **Une acquisition** reprenant les seules valeurs présentes ; provenance « champs d'achat hérités » |
| **Les deux sources pour un même bien** | **Jamais fusionnées automatiquement.** Deux acquisitions distinctes, chacune avec sa provenance. Si leurs données comparables ne les distinguent pas (montants égaux ou l'un absent, dates compatibles ou absentes), la paire est **signalée « doublon possible »** (A11). Elle n'est alors comptée **qu'une fois** dans les agrégations, sur la base de l'événement, jusqu'à ce que l'utilisateur confirme qu'il s'agit de deux acquisitions ou les réunisse. Si leurs données les distinguent (montants ou dates différents), ce sont deux acquisitions comptées séparément |
| **Documents des biens** | Non qualifiés, conservés ; aucune entrée automatique ; qualifiables (§3.5) |

**Garanties :**
- **Provenance.** Elle est conservée pour chaque information.
- **Rien n'est inventé.** Ni date, ni montant, ni fournisseur.
- **Rien n'est modifié dans les sources.** Ni Biens, ni À acheter, ni les colonnes héritées.
- **Idempotence.** Chaque enregistrement source n'est repris qu'une fois.
- **Ambiguïtés.** Celles qui ne sont pas résolues restent visibles.

**Probabilité des cas doubles.** Le cas « deux sources pour un même bien » est improbable par construction. L'acquisition depuis À acheter crée un nouveau bien sans renseigner les anciens champs, et ces champs ne sont plus exposés (RET-15). La règle est maintenue par sûreté.

---

## 7. Scénarios fonctionnels actualisés

| N° | Scénario | Comportement attendu | Biens | Analyse |
|---|---|---|---|---|
| G1 | Facture ajoutée depuis la fiche Bien | « Facture ou reçu d'achat », puis validation de la fiche | Document visible ; fiche inchangée | Le bien apparaît **à sa position commune**, avec ses ancêtres nécessaires |
| G2 | Apparition sans information extraite | Moteur absent : le bien est présent, informations vides marquées absentes | — | Présent ; aucune valeur inventée |
| G3 | « Autre document » | Manuel ajouté comme « Autre document » | Document visible | Aucun effet |
| G4 | Document antérieur qualifié plus tard | Un ancien document « non qualifié » est qualifié en facture, puis la fiche est validée | — | Entrée à la position commune |
| G5 | Transition vers une fiche préremplie | Commande « Analyse » : prix payé repris d'À acheter, chemin commun en lecture ; saisie du fournisseur, validation | Position de lecture conservée | Présent à la position commune |
| G6 | Transition vers une fiche existante | Commande mise en évidence ; fiche existante ; aucun doublon | — | Inchangé, ou acquisition ajoutée |
| G7 | Renommage depuis Analyse | Le bien est renommé dans Analyse | Renommé (LIN-02 appliquée) | Renommé |
| G8 | Déplacement depuis Biens | Ordinateur déplacé de Bureau vers Atelier | Nouvelle position | Même position ; la suite bureautique suit l'ordinateur |
| G9 | Déplacement depuis Analyse | Appareil déposé sur « Bureau » visible dans Analyse | Déplacé sous Bureau, selon les règles de Biens | Déplacé |
| G10 | Dépôt incompatible | Bien déposé sur « Services » | Aucun effet | Refus avec signal |
| G11 | Bien nouveau sans position | Ligne de facture créant un bien sans position choisie | Bien dans « À classer » de Biens | « À classer » visible comme ancêtre ; le classement dans Biens se répercute |
| G12 | Service seul dans Analyse | Premier abonnement sans rattachement | Aucun effet | Dans « Services », créé au besoin |
| G13 | Service rattaché à un bien | Abonnement déposé sur l'ordinateur | Aucun effet | Sous l'ordinateur |
| G14 | Nouvelle facture du service | Retrouvé par identité sous l'ordinateur ; acquisition ajoutée | — | Une seule ligne d'élément |
| G15 | Réception sans association | Partage, « Plus tard » | — | « À traiter » +1 (documents seulement) |
| G16 | Document à traiter et bien nouveau | Facture partagée, puis associée à un bien existant | — | Elle quitte « À traiter » ; le bien entre à sa position commune |
| G17 | Retrait d'un bien | Ordinateur vendu | Historique de Biens | Historique d'Analyse ; la suite bureautique rejoint « Services » |
| G18 | Terminaison d'un service | « Terminer » sur l'hébergement web | — | Historique d'Analyse ; dépenses toujours exploitables |
| G19 | Document partagé | Facture « ordinateur + licence » ; la licence est dissociée | Document sur l'ordinateur | Document sur l'ordinateur, plus sur la licence ; aucune copie |
| G20 | Reprise initiale | Anciens champs d'achat et événements d'À acheter repris séparément ; paire indistincte signalée et comptée une fois | Aucun effet | Biens à leur position commune ; historique pour les biens retirés |
| G21 | Branche sans acquisition | Cuisine sans acquisition | — | Non affichée |
| G22 | Suppression pour erreur | Bien avec acquisitions supprimé | Supprimé | Supprimé ; justificatifs dans « À traiter » ; éléments immatériels rattachés dans « Services » |

---

## 8. Vérifications de cohérence

| Domaine | Vérification | Résultat |
|---|---|---|
| Appartenance | Facture, fiche manuelle ou reprise : entrée à la position commune. Indépendante du moteur et de la complétude | Cohérent (G1 à G6, G20) |
| Ancêtres | Affichés seulement s'ils sont nécessaires ; jamais des acquisitions ; sans commande d'édition dans Analyse | Cohérent (G21) |
| Renommage, déplacement | Toujours répercutés ; règles de Biens appliquées ; cibles incompatibles refusées | Cohérent (G7 à G10) |
| Regroupements propres | Réservés aux éléments immatériels et à eux-mêmes ; jamais sous Biens | Cohérent |
| Éléments immatériels rattachés | Suivent le bien déplacé ; rejoignent « Services » s'il disparaît | Cohérent (G8, G17, G22) |
| Retrait, suppression, terminaison | Cinq opérations distinctes ; aucune suppression implicite | Cohérent |
| Historique | Biens retirés et éléments immatériels terminés ; exclus des agrégations actives, inclus dans les totaux cumulés | Cohérent |
| Reprise | Sans fusion présumée, sans double comptage, provenance conservée | Cohérent |
| Regroupements temporaires | « À classer » de Biens pour les biens ; « Services » pour les éléments immatériels ; « À traiter » pour les documents seulement | Cohérent ; l'« À classer » propre à Analyse (C2) est remplacé |
| Agrégations | Selon la position commune et la structure propre ; ancêtres sans dépense propre | Cohérent |
| Biens | Nature, fiche, gestes et historique inchangés. Ajouts : la qualification à l'ajout d'un document (C3-D8) et la commande « Analyse » du balayage (D de C1, C2) | Cohérent avec C2-D1 et C3-D4 |
| Blueprint | §1, §4, §6.1, §7.1, §8.2, §11 et §13 actualisés (§12) | Aucune contradiction résiduelle relevée |

---

## 9. Modalités reportées à la conception technique

1. Projection des biens et de leurs ancêtres dans Analyse ; structure propre des éléments immatériels ; contrôleur métier d'Analyse sur le socle commun (IDN-03).
2. Règles de dépôt (cibles admises et refusées).
3. Acquisitions, lignes, provenance, états des informations.
4. Type des documents (facture ou reçu, autre, non qualifié).
5. Document partagé : stockage, références, migration depuis la copie par bien, sauvegarde et restauration (SAU-*).
6. Reprise idempotente ; signalement des doublons possibles.
7. Historique d'Analyse.
8. Réception Android ; consultation interne ; notifications ; cinquième destination.
9. Actualisations normatives au moment de l'implémentation : cinq espaces, NAV-01, TAC-06, TAC-15, BIE-06, REP-04.

---

## 10. Versionnement et publication

### 10.1 État initial

| Élément | État |
|---|---|
| `main` | `08cc405`, aligné sur `origin/main` |
| Modifications V5 non commitées | Rapport V5-REF-05-C2 (non suivi) ; Blueprint V5 ; point d'entrée V5 ; segments V5 de `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md` |
| Modifications 4.1 | 102 entrées, identiques à l'inventaire consigné par V5-REF-06 |
| Laboratoire | `experiment/v5-01` @ `082794e`, local, non publié |

### 10.2 Commits

| Commit | Message | Périmètre |
|---|---|---|
| `7f59857` | docs(v5): REF-05-C2 final arbitrages of the Analyse functional design | Rapport V5-REF-05-C2, seul (1 fichier, trace historique) |
| `73a6208` | docs(v5): REF-06-C1 shared goods position in Analyse, R1/R2 closure, Blueprint and V5 index segments | Ce rapport ; Blueprint ; point d'entrée ; segments V5 de `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md` (5 fichiers). Le Blueprint et le point d'entrée portent aussi les actualisations de V5-REF-05-C2, restées non publiées jusque-là et en partie remplacées ici |
| Commit final | docs(v5): finalize REF-06-C1 report (publication proofs) | Ce rapport, §10.2, §10.4 et §11 |

**Isolement des index.** Il suit la méthode de V5-REF-06 : la version indexée est construite à partir de `HEAD`, avec les seuls remplacements V5. Les passages 4.1 restent dans la copie de travail.

### 10.3 Contrôles

| Contrôle | Résultat |
|---|---|
| Nature des fichiers | Markdown seulement |
| Secrets, données nominatives, corpus, dérivés | Aucun : documents de conception fonctionnelle, sans donnée de document réel |
| Laboratoire, patrimoine privé | Non concernés ; aucune branche ni ressource expérimentale publiée |
| Réserve d'historique (nom dans C21) | Inchangée ; aucune nouvelle exposition |

### 10.4 Preuves de publication

| Preuve | Résultat |
|---|---|
| Avance rapide | `git merge-base --is-ancestor origin/main main` vérifié après `git fetch` ; publication `08cc405..73a6208`, sans forçage |
| Référence distante | `git ls-remote origin refs/heads/main` → `73a6208ab2c10187c923ba995a0ff950bcab781f` |
| Commits distants | API GitHub : `7f59857c…` (1 fichier), `73a6208a…` (5 fichiers) |
| Contenus distants | Rapport V5-REF-05-C2 (37 427 octets), ce rapport (29 985 octets, version précédant ce complément), Blueprint (53 408 octets) présents sur `main` |
| Patrimoine restreint | Aucune référence `experiment*` sur le dépôt distant ; `contents/experiments` → Not Found |
| Contrôle de confidentialité | Recherche sensible à la casse sur le diff sortant (adresses, clés, phrases secrètes, téléphones, IBAN, corpus ATI et FCC, `c21_annotate`, noms de PDF, `experiments/`) : aucune occurrence |
| Travaux parallèles 4.1 | `git status --short` identique, ligne à ligne, à l'inventaire de V5-REF-06 (102 entrées) ; les passages 4.1 de `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md` restent dans la copie de travail, non commités |
| Laboratoire | `experiment/v5-01` @ `082794e`, inchangé ; sa copie de travail (Blueprint modifié, `docs/rapport-v5/` non suivi, antérieurs) est intacte |

Le commit final de ce rapport est vérifié de la même manière ; son identifiant figure dans le message de livraison.

**Réserves maintenues :**
- laboratoire non publiable (`tooling/c21_annotate.py`, corpus restreints) ;
- nom de personne présent dans l'historique publié de C21 (réécriture interdite) ;
- copies documentaires antérieures dans la copie de travail du laboratoire, non touchées.

---

## 11. Verdicts

| Objet | Verdict |
|---|---|
| **Clôture fonctionnelle d'Analyse** | **Close : conception fonctionnelle prête pour la conception technique après clôture de 4.1.** Position commune des biens, représentation sélective, organisation complémentaire, appartenance automatique, qualification documentaire, historique matériel et immatériel, reprise non destructive : établis, sans arbitrage résiduel ni contradiction relevée |
| **Versionnement et publication** | **Satisfait.** Commits atomiques et isolés de 4.1, publiés en avance rapide et vérifiés sur le dépôt distant. Aucun patrimoine restreint publié ; travaux parallèles et laboratoire intacts ; réserves du §10.4 maintenues |

Aucune conception technique ni implémentation n'est engagée.
