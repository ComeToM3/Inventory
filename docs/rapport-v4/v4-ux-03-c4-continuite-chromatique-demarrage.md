# V4-UX-03-C4 — Continuité chromatique du démarrage applicatif

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-03-c4` (mandat reçu : **V4-UX-03-C4**)  
**Base :** V4-UX-03 · C2 · C3  
**Version :** `2.0.0+6195` · APK arm64 **`versionCode=14198`**  
**Install Moto :** **OK** — Wi‑Fi · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 21:18:33`  
**Nature :** dominante d’harmonie dès la première phase accessible · miroir launch · thèmes splash

---

## 1. Démarrage avant intervention

| Phase | Comportement observé / code |
|---|---|
| Splash système Android 12+ | `LaunchTheme` + `@color/splash_background` **fixe** `#0B3D3A` (teal historique) puis `#293E52` |
| `windowBackground` / logo | `launch_background` + `splash_icon` (centré) |
| Thème nuit OS | `values-night` → `Theme.Black` (risque de flash noir) |
| NormalTheme | `?android:colorBackground` (fond système clair/sombre) |
| Flutter `main` | `runApp` immédiat, thème Minéral jusqu’à `AppearancePreferences.load()` (Drift) |
| Boot UI | `Scaffold` + `CircularProgressIndicator` sur surface claire par défaut |

La préférence chromatique vivait **uniquement** dans Drift (`appearance.harmony`), inaccessible au splash natif et au premier frame Flutter.

---

## 2. Possibilités et limites techniques

| Capacité | Accessibilité |
|---|---|
| Lire Drift avant le premier paint natif | **Non** (SQLite après init Flutter) |
| Miroir SharedPreferences de la dominante | **Oui** (lisible dès `Activity.onCreate`) |
| Personnaliser `windowSplashScreenBackground` (API 31+) | Attributs de **thème** ; `Activity.setTheme(LaunchTheme.<harmonie>)` **avant** `installSplashScreen()` — supporté par l’API, efficacité OEM variable |
| Colorer la fenêtre Activity + barres système | **Oui** (`ColorDrawable` + status/nav) |
| Appliquer l’harmonie au premier `MaterialApp` | **Oui** (lecture du miroir dans `main()` avant `runApp`) |
| Icône launcher dynamique par harmonie | **Non** (icône adaptative unique) |

**Limite documentée :** sur Android 12+, le splash **système** (écran logo) est ancré au thème d’activité. Malgré 21 `LaunchTheme.*` et `setTheme`, un bref flash sur la couleur de repli Minéral peut subsister selon l’OEM (Motorola). La dominante sélectionnée est ensuite garantie sur la **fenêtre Activity** et toute la phase Flutter.

---

## 3. Solution retenue

1. **Miroir** `HarmonyLaunchCache` (Dart + Kotlin) : mêmes clés que la préférence utilisateur (`appearance.harmony` + dominante ARGB) dans `FlutterSharedPreferences` — **pas** un réglage indépendant ; Drift reste la source de vérité.  
2. **21 thèmes** `LaunchTheme.<id>` + drawables `launch_background_<id>` (logo inchangé, fond = dominante prescrite).  
3. **`MainActivity.onCreate`** : `setTheme(launchThemeRes)` → `installSplashScreen()` → peinture fenêtre/barres avec dominante miroir → `super.onCreate()`.  
4. **`main()`** : lit le miroir, initialise `AppearancePreferences` avec cette harmonie avant le chargement Drift ; le scaffold de boot utilise la dominante (plus de fond clair).  
5. **Resync** après `load()`, `setHarmony()`, restauration inventaire.  
6. **Repli** : Minéral `#293E52` (identique à `AppearanceDefaults`).  
7. **Icône application** : fond adaptatif `#0B3D3A` → `#293E52` (identité Minéral, logo/premier plan inchangés).  
8. **Thèmes night** : alignés sur le jour (plus de `Theme.Black` imposé par l’OS).

---

## 4. Modifications réalisées

| Fichier / zone | Rôle |
|---|---|
| `lib/app/appearance/harmony_launch_cache.dart` | Miroir SharedPreferences |
| `lib/app/appearance/appearance_preferences.dart` | Sync miroir ; bootstrap cache |
| `lib/main.dart` | Lecture cache avant `runApp` |
| `lib/app/inventory_app.dart` | Boot scaffold dominant ; reload après restore |
| `HarmonyLaunchCache.kt` | Lecture miroir + map 21 `R.style.LaunchTheme_*` |
| `MainActivity.kt` | `setTheme` + splashscreen + chrome fenêtre |
| `res/values/colors.xml` | `splash_*` × 21 + icône `#293E52` |
| `res/drawable/launch_background_*.xml` × 21 | Logo + dominante |
| `res/values(-night)(-v31)/styles.xml` | `LaunchTheme` + variantes |
| `android/app/build.gradle.kts` | `androidx.core:core-splashscreen` |
| `pubspec.yaml` | `shared_preferences` · version `+6195` |
| Tests appearance | Contrats miroir / 21 dominantes |

**Préservé :** 21 palettes C3, logo `splash_icon`, moteur arborescent, données utilisateur (`firstInstallTime` inchangé).

---

## 5. Synchronisation et persistance

```
Drift appearance.harmony  ──load/set/restore──►  SharedPreferences (miroir)
                                                      │
                    ┌─────────────────────────────────┼────────────────────────┐
                    ▼                                 ▼                        ▼
            main() thème Flutter          MainActivity setTheme         fenêtre / barres
```

| Événement | Comportement |
|---|---|
| Changement d’harmonie | Écrit Drift + miroir immédiatement |
| Force-stop / cold start | Lit miroir (native + Dart) |
| Mise à jour APK | Miroir conservé ; premier `load()` resynchronise |
| Miroir absent / invalide | Minéral |
| Restauration sauvegarde | `_appearance.load()` + sync miroir |

Preuve appareil : miroir actif `titane` + dominante `0xFF343D49` dans `FlutterSharedPreferences.xml`.

---

## 6. Preuves visuelles

Annexes : `docs/rapport-v4/_v4-ux-03-c4/`

| Artefact | Contenu | Niveau |
|---|---|---|
| `cold-<harmonie>-t00…t05.png` | Séquences cold start (campagne partielle) | *observé* |
| `settled-<harmonie>.png` | UI stabilisée post-démarrage | *observé* / *mesuré* |
| `postfix-titane-t*.png` / `settled` | Contrôle après thèmes dynamiques + icône | *observé* / *mesuré* |

Campagne automatique des 21 cold starts **interrompue** à la demande (validation visuelle utilisateur suffisante pour l’UI) ; **9 harmonies** entièrement capturées avant arrêt (Jazz → Titane).

---

## 7. Qualification (Motorola)

### 7.1 Continuité dominante (fenêtre / UI)

| Harmonie (échantillon) | Early coin Δ vs dominante | Settled AppBar/Nav |
|---|---:|---|
| Jazz, Funk, Swing, Classique, Minéral, Graphite, Pigments, Encre, Titane | **0** (séquence cold) | **0** |
| Titane post-14198 (settled) | — | AppBar **Δ 0** |

### 7.2 Splash système (logo)

Personnalisation via `LaunchTheme.<harmonie>` + `setTheme` **implémentée**. Sur les frames immédiates post-`am start`, un fond Minéral peut encore apparaître brièvement (contrainte splash API 31 / OEM) avant la fenêtre à la dominante miroir — **ne pas confondre** avec une personnalisation native système complète et fiable à 100 %.

### 7.3 Durées cold start (`am start -W` TotalTime)

| Mesure | TotalTime (ms) |
|---|---:|
| Baseline (début campagne) | 6126 |
| Jazz … Titane (n=9) | 5939 – 6194 |
| Post-fix Titane (spot) | ≈ 6035 – 6644 |

Pas de temporisation artificielle ajoutée. Écart vs baseline **négligeable** (~±5 %).

### 7.4 Non-régression / données

| Contrôle | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | **23/23** (dont launch cache) | *testé* |
| 21 dominantes mandatées | Assert tests | *testé* |
| `firstInstallTime` | Préservé | *observé* |
| Palettes / composition arbre | Non modifiées | *implémenté* |

---

## 8. Limites résiduelles

1. **Splash système Android 12+** : la couleur du tout premier overlay logo peut rester le repli Minéral selon l’OEM malgré `setTheme` — la continuité fiable commence à la fenêtre Activity / Flutter.  
2. Qualification cold **21/21** non bouclée (arrêt utilisateur) ; 9/21 + contrôles ciblés + réception visuelle UI.  
3. Icône launcher : fond unique Minéral (pas dynamique par harmonie — non supporté proprement). Cache lanceur possible après update.  
4. Réception esthétique du splash **non déclarée** formellement.

---

## 9. Verdict

| Dimension | Verdict |
|---|---|
| Personnalisation splash **natif système** (overlay logo API 31+) | **Partielle / best-effort** (thèmes + `setTheme` ; fiabilité OEM non totale) |
| Personnalisation **première phase Flutter** + fenêtre Activity | **Conforme** (miroir + dominante exacte) |
| Continuité chromatique observable (hors micro-flash système) | **Conforme** sous réserve splash OEM |
| Fiabilité / performances démarrage | **Conforme** (pas de délai artificiel ; TotalTime stable ~6 s) |
| Préservation des acquis (21 harmonies, logo, données) | **Conforme** |

Aucun mandat V4-UX-04 engagé. Aucun commit.

**Arrêt** après installation `14198` et livraison du présent rapport.
