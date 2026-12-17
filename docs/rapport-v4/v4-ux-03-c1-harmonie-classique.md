# V4-UX-03-C1 — Introduction de l’harmonie chromatique Classique

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-03-c1` (mandat reçu : **V4-UX-03-C1**)  
**Base :** V4-UX-03 (chrome unifié) · V4-UX-02-C2 (composition arbre)  
**Version :** `2.0.0+6191` · APK arm64 **`versionCode=14191`**  
**APK :** `dist/android/inventory-v4-ux-03-c1-harmonie-classique-2.0.0+6191-arm64-debug.apk`  
**Install Moto :** **OK** — Wi‑Fi · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 20:08:45`  
**Nature :** cinquième harmonie complète — sans nouveau mécanisme de thème  

---

## 1. Palette complète Classique

### Titres / icônes

| Rôle | Couleur |
|---|---|
| Inventaire | `#2C4C3B` |
| Emplacement structurel | `#055233` |
| Contexte matériel | `#053C27` |
| Bien contenant | `#054F5C` |
| Bien | `#123476` |
| Action | `#300C5E` |

### Surfaces hiérarchiques

| Zone | Couleur |
|---|---|
| Fond maître | `#DDDCD4` |
| Parent structurel | `#E4E0D4` |
| Contexte matériel | `#B7CBB9` |
| Contenant matériel | `#B9C9D0` |
| Convergence lumineuse | `#F7F8F6` (partagée) |

### Chrome applicatif

| Rôle | Couleur |
|---|---|
| Dominante | `#2C4C3B` |
| Dominante profonde | `#1D3327` |
| Accent sélection | `#B7CBB9` |
| Surface neutre | `#F7F8F6` |
| Focus / soft / muted / outline / nav | compléments sobres (`HarmonyChromePalettes.classique`) |

Signature graphique inchangée : densité 60 %, lumière 51→79 %, fusion 11 %.

---

## 2. Modifications réalisées

| Fichier | Changement |
|---|---|
| `chromatic_harmony.dart` | `ChromaticHarmonyId.classique` + palettes titres/surfaces |
| `harmony_chrome.dart` | Chrome Classique + `forId` |
| `app_strings.dart` | `harmonyClassique = 'Classique'` |
| `settings_screen.dart` | libellé sélecteur |
| Tests appearance | 5 harmonies ; contrat Classique ; non-régression des 4 existantes |

**Non modifié :** `tree_zone_surface.dart` (moteur V4-UX-02-C2).  
**Préservé :** harmonies Minéral/Jazz/Funk/Swing (assert tests + AppBar Motorola).  
**Persistance :** clé `appearance.harmony` = `classique` ; choix courant non écrasé à l’update.

---

## 3. Preuves Motorola (`14191`)

Annexes : `docs/rapport-v4/_v4-ux-03-c1/`

| Capture | Contenu | Niveau |
|---|---|---|
| `settings-classique-selected.png` | Sélecteur, Classique choisie | *observé* |
| `classique-biens.png` / `stock` / `acheter` / `actions` | 4 espaces | *observé* |
| `classique-biens-apres-switch.png` | Retour Classique après Jazz | *observé* |
| `classique-biens-apres-restart.png` | Après cold restart | *observé* |
| `mineral-biens-ux03.png` / `jazz-biens-nonreg.png` / `swing-biens-ux03.png` | Non-régression + complément V4-UX-03 | *observé* |
| `zoom-*.png` | Glyphes / titres | *mesuré* |

### 3.1 Identité Classique (*mesuré*)

| Échantillon | Attendu | Δ RGB |
|---|---|---:|
| AppBar | `#2C4C3B` | **0** |
| Zone statut / profonde | `#1D3327` | **0** |
| Maître libre | `#DDDCD4` | **0** |
| Lumière x≈90 % | ≈ `#F7F8F6` | **1** |
| Inventaire titre = icône | `#2C4C3B` | **0** |
| Après restart AppBar / maître | Classique | **0** |

Crops : pixels glyph dominants ≈ couleurs de rôle (Inventaire / Appartement / Chambre / Support / Jeep) ; traits de liaison restent hors palette titre (attendu).

### 3.2 Contrastes Classique (*mesuré*)

| Paire | Ratio |
|---|---:|
| Blanc / dominante AppBar | 9,53 |
| Texte secondaire / neutre | 5,55 |

### 3.3 Actualisation & non-régression (*observé* / *mesuré*)

| Harmonie | AppBar Δ vs dominante | Niveau |
|---|---:|---|
| Classique | 0 | *mesuré* |
| Jazz (switch) | 0 | *mesuré* |
| Minéral | 0 | *mesuré* |
| Swing | 0 | *mesuré* |

### 3.4 Complément V4-UX-03

Captures AppBar Minéral / Jazz / Swing / Classique sur Biens après déverrouillage — comble l’observation appareil restée en attente en V4-UX-03 (*observé*).

---

## 4. Compilation / données

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | **14/14** OK | *testé* |
| Build / install | `14191` Success | *compilé* / *installé* |
| Données | `firstInstallTime` inchangé | *observé* |

---

## 5. Limites

1. Réception esthétique **non déclarée**.  
2. Un `restart` a momentanément perdu le focus au profit de ChatGPT (règle focus) ; reprise via `ensure` uniquement — capture de persistance obtenue ensuite.  
3. Action titre `#300C5E` non échantillonnée sur Biens (pas de feuille action visible dans le cadre capturé) — couverte par tests unitaires de palette.

---

## 6. Verdict

| Dimension | Verdict |
|---|---|
| Conformité technique (registre + chrome + sélecteur) | **Conforme** |
| Conformité chromatique observable Classique | **Conforme** (*mesuré* / *observé*) |
| Préservation des 4 harmonies + V4-UX-02-C2 | **Conforme** |
| Persistance / actualisation | **Conforme** |
| Réception esthétique | **Non déclarée** |

Aucun mandat V4-UX-04 engagé.

**Arrêt** après installation `14191` et livraison du présent rapport.
