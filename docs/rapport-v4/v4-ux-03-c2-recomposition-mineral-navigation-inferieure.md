# V4-UX-03-C2 — Recomposition de Minéral et harmonisation de la navigation inférieure

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-03-c2` (mandat reçu : **V4-UX-03-C2**)  
**Base :** V4-UX-03 · V4-UX-03-C1 · V4-UX-02-C2  
**Version :** `2.0.0+6193` · APK arm64 **`versionCode=14193`**  
**Install Moto :** **OK** — Wi‑Fi · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 20:18:03`  
**Nature :** recomposition Minéral (bleu ardoise) + dominante commune AppBar / navigation inférieure

---

## 1. Palette complète du nouveau Minéral

### Titres / icônes

| Rôle | Couleur |
|---|---|
| Inventaire | `#354652` |
| Emplacement structurel | `#40566B` |
| Contexte matériel | `#183C59` |
| Bien contenant | `#315F65` |
| Bien | `#234B38` |
| Action | `#28143F` |

### Surfaces hiérarchiques

| Zone | Couleur |
|---|---|
| Fond maître | `#D5D9DE` |
| Parent structurel | `#E0DED5` |
| Contexte matériel | `#ADBFD2` |
| Contenant matériel | `#C4D2C5` |
| Convergence lumineuse | `#F7F8F6` (partagée) |

### Chrome applicatif

| Rôle | Couleur |
|---|---|
| Dominante | `#293E52` |
| Dominante profonde | `#1E2E3D` |
| Accent sélection | `#ADBFD2` |
| Surface neutre | `#F7F8F6` |
| Focus / soft / muted / outline / nav | compléments sobres (`HarmonyChromePalettes.mineral`) |

Signature graphique inchangée : densité 60 %, lumière 51→79 %, fusion 11 %.

---

## 2. Modifications réalisées

| Fichier | Changement |
|---|---|
| `chromatic_harmony.dart` | Palettes titres / surfaces Minéral → bleu ardoise |
| `harmony_chrome.dart` | Chrome Minéral (dominante `#293E52`, accent `#ADBFD2`, profonde `#1E2E3D`, compléments) |
| `app_theme.dart` | `NavigationBarTheme` : fond = dominante ; libellés blancs ; icônes non sélectionnées blanches ; indicateur = accent ; icône sélectionnée = dominante ; `systemNavigationBarColor` = dominante |
| Tests appearance | Contrats Minéral C2 + non-régression Jazz / Funk / Swing / Classique |

**Non modifié :** `tree_zone_surface.dart` (moteur V4-UX-02-C2) ; palettes Jazz, Funk, Swing, Classique.  
**Réutilisation :** `HarmonyChromePalettes` / `AppTheme.forHarmony` uniquement — aucune résolution chromatique parallèle pour la navigation.  
**Persistance :** clé `appearance.harmony` inchangée ; identifiant `mineral` conservé.

---

## 3. Preuves Motorola (`14193`)

Annexes : `docs/rapport-v4/_v4-ux-03-c2/`

| Capture | Contenu | Niveau |
|---|---|---|
| `settings-mineral.png` | Sélecteur, Minéral choisie | *observé* |
| `mineral-biens.png` / `mineral-stock.png` | Encadrement AppBar + nav Minéral | *observé* |
| `jazz-biens.png` / `funk-biens.png` / `swing-biens.png` / `classique-biens.png` | Plein écran des 5 harmonies | *observé* |
| `mineral-biens-final.png` | Retour Minéral après cycle des 5 | *observé* |

### 3.1 Correspondance AppBar ↔ navigation inférieure (*mesuré*)

Échantillons RGB sur captures plein écran Biens ; dominante attendue = chrome de l’harmonie.

| Harmonie | Dominante | AppBar Δ | Nav (centre) Δ | Niveau |
|---|---|---:|---:|---|
| Minéral | `#293E52` | **0** | **0** | *mesuré* |
| Jazz | `#34364D` | **0** | **0** | *mesuré* |
| Funk | `#38492C` | **0** | **0** | *mesuré* |
| Swing | `#533B30` | **0** | **0** | *mesuré* |
| Classique | `#2C4C3B` | **0** | **0** | *mesuré* |

Échantillon latéral nav (pilule sélection Biens) = accent clair de l’harmonie (Δ élevé vs dominante — attendu).

### 3.2 États de destination (*mesuré* / *observé*)

Sur Minéral Biens (et analogiquement les 4 autres) :

| Élément | Attendu | Observation |
|---|---|---|
| Icônes non sélectionnées | blanc | pixels `#FFFFFF` (ex. Stock) |
| Libellés | blanc | pixels blancs / quasi-blancs sur libellés |
| Indicateur | accent `#ADBFD2` | région Biens : milliers de pixels accent |
| Icône sélectionnée | dominante | région Biens : milliers de pixels dominante sur glyphe |
| Forme / dimensions indicateur | inchangées | *observé* |

### 3.3 Identité Minéral vs Classique (*mesuré* / *observé*)

| Échantillon | Minéral | Classique | Δ RGB max |
|---|---|---|---:|
| AppBar | `#293E52` | `#2C4C3B` | **23** |
| Fond maître | `#D5D9DE` | `#DDDCD4` | **10** |
| Titre Inventaire (chasse pixel) | `#354652` | — | hits ≥45 (Δ≤6) |

Distinction bleu ardoise / vert forêt immédiatement perceptible sur captures côte à côte (*observé*).

### 3.4 Contrastes (*mesuré*)

| Harmonie | Blanc / dominante | Dominante / accent |
|---|---:|---:|
| Minéral | 11,02 | 5,86 |
| Jazz | 11,79 | 7,47 |
| Funk | 9,73 | 5,82 |
| Swing | 10,31 | 6,02 |
| Classique | 9,53 | 5,56 |

Lisibilité des quatre destinations : *observé* sur les cinq captures plein écran.

### 3.5 Actualisation dynamique (*observé*)

Enchaînement Réglages → Minéral → Jazz → Funk → Swing → Classique → Minéral : AppBar, navigation inférieure et surface de travail actualisés simultanément à chaque choix ; capture `mineral-biens-final.png` confirme le retour.

### 3.6 Préservation composition arborescente (*observé* / *mesuré*)

| Critère | Résultat |
|---|---|
| Moteur V4-UX-02-C2 | non modifié |
| Densité 60 % / fusion 11 % / lumière 51→79 % | inchangés (contrats tests) |
| Maître Minéral `#D5D9DE` | Δ **0** |
| Traits de liaison / géométrie arbre | *observé* inchangés |
| Correspondance titres ↔ icônes | contrat préservé (tests + hits Inventaire) |

---

## 4. Compilation / non-régression / données

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | **16/16** OK | *testé* |
| Build / install | `14193` Success | *compilé* / *installé* |
| Jazz / Funk / Swing / Classique AppBar | Δ **0** vs dominantes historiques | *mesuré* |
| Données | `firstInstallTime` inchangé | *observé* |

---

## 5. Limites

1. Réception esthétique **non déclarée**.  
2. La pastille de geste système Android reste claire au-dessus de la barre colorée (comportement OS) ; la surface utile de la `NavigationBar` Inventory est bien à la dominante.  
3. Aucun enregistrement vidéo (non demandé).

---

## 6. Verdict

| Dimension | Verdict |
|---|---|
| Conformité technique (palettes + thème nav unifié) | **Conforme** |
| Conformité chromatique observable (Minéral + encadrement 5×) | **Conforme** (*mesuré* / *observé*) |
| Distinction Minéral / Classique | **Conforme** |
| Préservation Jazz / Funk / Swing / Classique + V4-UX-02-C2 | **Conforme** |
| Actualisation / persistance données | **Conforme** |
| Réception esthétique | **Non déclarée** |

Aucun mandat V4-UX-04 engagé. Aucun commit.

**Arrêt** après installation `14193` et livraison du présent rapport.
