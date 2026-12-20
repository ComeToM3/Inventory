# V4-REF-16-C1 — Finalisation : contrastes résiduels et destination explicite depuis la fiche du besoin

**Mandat :** « Inventory V4.1 — Consolidation des acquisitions et construction assistée de l'environnement utilisateur », §1 (aucun identifiant fourni ; étape 1 enregistrée sous `V4-REF-16-C1`, le reste du mandat sous `V4-REF-17`).
**Statut :** rapport intermédiaire. Synthèse cumulative : `v4-ref-17-construction-assistee-environnement.md`.
**Base :** V4-REF-16 (`v4-ref-16-destination-acquisitions-lisibilite-harmonies.md`, §12 réserves et arbitrage ouvert).

## 1. Besoin

Le rapport REF-16 laissait :

- des titres d'arbre sous le seuil de lecture (31 couples sur 126, dont 2 sous 3:1 en Swing) ;
- des traits et une pastille de cloche hors du mécanisme de lisibilité ;
- des boutons pleins sans contraste de forme en expression sombre ;
- un arbitrage : la fiche du besoin présumait Biens (« Acheté »).

Le mandat autorise les ajustements minimaux nécessaires et tranche l'arbitrage : la destination doit être choisie explicitement.

## 2. Décisions et mécanismes

| Sujet | Avant | Après |
|---|---|---|
| Titres et icônes d'arbre | Table A affichée telle quelle | `HarmonyForegrounds.titles` : chaque couleur de la table A est portée à 4,5 sur toutes les surfaces de l'harmonie (`surfacesOf`), **luminosité seule** (`ensureContrastKeepingHue`). `ResolvedAppearanceColors.resolve` lit cette résolution, qui reste la source unique des titres. |
| Trait neutre (`treeGuide`) | `#8A9695` en clair : 1,56 à 2,36:1 | `HarmonyForegrounds.treeStroke` ≥ 3 sur les surfaces de l'arbre (`treeSurfacesOf`), en glissant vers `bodyText`. Les 6 harmonies sombres sont inchangées. |
| Accent d'attache | `guideAccentFor` non borné (Jazz, terracotta : 2,96) | Même mélange, puis luminosité portée à 3 sur les surfaces de l'arbre ; résultat mis en cache par harmonie. Les couleurs legacy restent la base (choix documenté : géométrie et accents visuellement stables). |
| Pastille de la cloche | Blanc sur `#C16B48` (≈ 3,9) | Terracotta à la luminosité la plus proche qui atteint 3 contre la dominante et porte un chiffre à 4,5 ; chiffre `#1A1A1A`. Couleur exacte dans 10 harmonies, éclaircie dans 11. |
| Bouton plein | Fond `dominant` (quasi invisible sur une surface sombre) | Fond `primary`, libellé `onPrimary`. Inchangé en clair ; accent lisible en sombre. |
| Fiche du besoin | « Acheté » → acquisition vers Biens | **Acquérir vers Biens** et **Acquérir vers Stock** en pleine largeur, mêmes libellés et icônes que le balayage ; « Abandonner » dessous. `PurchaseAcquireScreen.initialDestination` est désormais **obligatoire** : aucun appelant ne peut présumer une destination. |

Mesures sur l'implémentation (test de mesure jetable, retiré) :

- 31 titres sur 126 ajustés, au plus 26 % de luminosité (Swing) ;
- les traits neutres des 15 harmonies claires portés au seuil ;
- la pastille éclaircie dans 11 harmonies.

Teinte et saturation sont conservées à l'arrondi 8 bits près (≤ 4° de teinte), et les six rôles restent distincts dans chaque harmonie.

## 3. Acquis préservés

- La palette d'identité (`ChromaticHarmonies.*.titles`, tables A et B), les surfaces, l'AppBar, la navigation, le FAB et le cache de démarrage (CHR-05) sont inchangés.
- Une couleur conforme reste exacte (Classique, Minéral : tests existants inchangés).
- La distinction terracotta de la cloche / titre `action` de l'arbre Actions est conservée : sémantique Action contre rôle d'arbre (CHR-06, exceptions).
- Les règles d'acquisition sont inchangées :
  - quantité, partiel ou complet ;
  - valorisation explicite ;
  - Stock existant conservé ou remis à 1 ;
  - refus d'un homonyme ;
  - transaction unique.

  Les deux entrées, balayage et fiche, ouvrent le même écran, sur lequel la destination reste modifiable.

## 4. Vérifications (qualification technique)

- `harmony_foregrounds_test.dart` :
  - titres à 4,5 sur toutes les surfaces des 21 harmonies, teinte conservée, rôles distincts ;
  - titres conformes exacts ;
  - trait neutre ≥ 3 ;
  - accents d'attache des 6 couleurs legacy ≥ 3 ;
  - pastille ≥ 3 sur la barre, chiffre ≥ 4,5, teinte terracotta ;
  - bouton plein : `primary`, libellé ≥ 4,5, forme ≥ 3 en sombre ;
  - publication de `treeGuide` et `bellBadge`.
- `to_buy_acquisition_swipe_test.dart` (fiche du besoin) :
  - deux commandes présentes, « Acheté » absent, « Abandonner » présent ;
  - chaque commande ouvre l'acquisition avec sa destination.
- Tests d'apparence (36) et d'acquisition (6) réussis.

La suite complète est exécutée à la clôture (rapport consolidé).

## 5. Limites

- Ces seuils ne valent pas mesure perceptive sur l'appareil : qualification sur appareil et réception attendues.
- L'écran d'acquisition garde son bouton de validation « Acheté » : c'est la confirmation de l'achat, pas un choix de destination.

## 6. Référentiel actualisé

- ACH-03 (entrées depuis la fiche).
- CHR-04.3 et .5.
- CHR-06.5 à 9, exceptions, critères et statut.
- RET-24 (« Acheté » de la fiche).
- RET-25 (titres affichés tels que la table A ; traits et pastille hors mécanisme).
- Annexe A.

## 7. Verdict

Objectif §1 satisfait en code et en tests (qualification technique). Qualification sur appareil et réception utilisateur attendues.
