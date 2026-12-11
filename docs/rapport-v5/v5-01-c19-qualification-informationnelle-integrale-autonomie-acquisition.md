# V5-01-C19 — Qualification informationnelle intégrale et autonomie d’acquisition documentaire

**Cycle :** V5-01-C19  
**Date :** 2026-12-10  
**Statut :** Mandat terminé — en attente de décision propriétaire  
**Orientation :** B — poursuite recherche, **sans** intégration produit

---

## 1. Mission et orientation stratégique

Étendre la qualification au-delà des totaux vers l’ensemble des informations nécessaires à une **exploitation documentaire autonome simulée** (biens, associations, provenance), sans implémenter Inventory.

Perspective propriétaire (recherche seulement) : le document comme porte d’entrée potentielle — **non** une autorisation Blueprint/produit.

---

## 2. ATI — décision juridique

**Verdict : admissible avec réserve** pour évaluation générative **locale hors ligne** dans V5-01.

Fondements : `CORPUS.md` (évaluation locale) + autorisation conditionnelle C19 + registre C9.  
Exclus : entraînement, commercialisation du corpus, redistribution, intégration produit.  
Incertitude résiduelle : droit d’auteur des commerçants tiers dans les dossiers ATI ; ce n’est pas un avis d’avocat.

Détail : `C19_ATI_LEGAL_DECISION.json`.

---

## 3. Corpus et transfert C18 figé (avant adaptation)

| Ensemble | n | Rôle |
|---|---:|---|
| ATI independent | 12 (évalués **8**) | qualification |
| ATI design | 8 | caractérisation |
| C18 synthétique / hors C10 | références préservées | non re-qualifiés comme indep. C19 |

Droits : recherche avec réserve. Manifeste : `corpus_ati/MANIFEST.json`.

### Totaux et champs (indépendant n=8, gen + resolve C18)

| Champ | Exactitude stricte | Silencieux | Abstention |
|---|---:|---:|---:|
| `document_total` | **75 %** | **12,5 %** | 12,5 % |
| Marchand | 25 % | 50 % | 25 % |
| Date | **0 %** | 100 % | — |
| Référence | 83 % | 17 % | — |
| Rappel montants de lignes | **~30 %** | — | — |
| Lien libellé↔montant | **0 %** | — | — |
| Docs autonomes (sim.) | **25 %** | — | — |

Préservation : **0** total C16 correct dégradé par C18.  
C18 reste forte sur totaux **synthétiques** ; le transfert ATI réel est **partiel** et révèle l’insuffisance hors totaux.

Fichier : `C19_INTEGRAL_SUMMARY.json`.

---

## 4. Biens et associations

- Oracles ATI : souvent `label`+`amount` seulement ; **taux qty annoté = 0** sur le lot sélectionné → associations qté×PU non qualifiables statistiquement.
- Filtre heuristique biens vs taxes/frais/totaux : prototype seulement.
- Candidats « biens » simulés : 13 ; dont 10 marqués autonomes **au niveau ligne** — mais l’autonomie **document** reste à 25 % (marchand/date/totaux).
- Une information correcte mal associée demeure une erreur : le lien libellé↔montant mesuré à **0** indique un obstacle majeur.

---

## 5. Exploitation autonome (simulation lab)

Critères : évidence textuelle + cohérence + absence de silencieux critiques — **pas** le score verbal du modèle.

| Niveau | Résultat |
|---|---|
| Total seul | souvent exploitable |
| Document complet | rarement (25 %) |
| Bien potentiel | partiel ; sans garantie d’être un bien Inventory |

Rien n’a été créé dans l’app. Provenance : textes + actions de resolve tracées dans les JSON.

---

## 6. Orchestration document complet

L’adaptatif C18 (totaux sans gen) **ne se transpose pas** automatiquement à l’interprétation intégrale : marchand/lignes/dates exigent encore la génération dans le protocole C19 → mêmes ~128 s/doc que le chemin gen complet sur n=8.

Le bénéfice C18 « 59 s vs 253 s » concernait les **totaux** ; le présenter comme accélération intégrale serait trompeur.

Déterministe seul sur ATI independent (n=12) : ~42 % totaux corrects, 0 % silencieux, beaucoup d’abstentions.

---

## 7. Android — PDF, parité, résidence

| Capacité | Résultat |
|---|---|
| Extracteur PDF on-device (`c19_pdf_extract`, FlateDecode) | **Partiel** — OK sur u024 (texte Amazon) ; échec u026 (image/encodage) |
| Pipeline PDF→gen→resolve | Extract+gen exécutés on-device pour u024 ; **abstention** générative ; resolve non déclenché |
| Parité PC–Android | Non établie sur ce cas (PC C18 OK sur texte lab u024 ; Android extract→gen abstient) |
| `llama-server` résident | Binaire poussé ; **écoute non confirmée** ; appareil ensuite hors ADB |

Demande : reconnecter le Motorola (`C19_OWNER_REQUEST.md`).

---

## 8. Accélération PC

**RX 6600 XT détectée** + runtime Vulkan présent.  
`llama-cli --list-devices` → **(none)** : build lab **CPU seulement**.  
**Aucun gain GPU démontré.** Piste : build Vulkan/HIP sans nouvelle campagne de modèles (`C19_GPU_ACCEL_STATUS.json`).

---

## 9. Intervention humaine

Le temps machine (~2 min/doc) peut rester acceptable **si** l’autonomie est fiable.  
Aujourd’hui, la réduction d’effort est **limitée** : totaux souvent bons, mais marchand/date/lignes/associations imposent une relecture.  
Détail : `C19_HUMAN_EFFORT.json`.

---

## 10. Questions de clôture

1. **ATI génératif local :** oui, **avec réserve** (pas entraînement/commercial/redistrib/produit).  
2. **Documents évalués :** 8 ATI independent (+ design/det) ; HF/FCC non re-centraux.  
3. **C18 avant adaptation :** totaux 75 % / silencieux 12,5 % ; hors totaux faible.  
4. **Au-delà des totaux :** insuffisant (marchand/date/lignes).  
5. **Biens/qté/prix/montants :** montants partiels ; associations libellé↔montant non démontrées ; qty non oraculisées.  
6. **Biens autonomes (sim.) :** ~77 % des candidats ligne, mais docs 25 %.  
7. **Erreurs parmi « fiables » :** totaux silencieux 12,5 % sur n=8 ; autonomie document trop rare pour un taux d’erreur conditionnel robuste.  
8. **Préservation :** oui pour totaux C16→C18.  
9. **Intervention humaine :** marchand, date, lignes, biens vs frais, champs incertains.  
10. **Adaptatif intégral :** pas de gain de latence vs gen complète sous le protocole actuel.  
11. **Warm Android :** non démontré.  
12. **GPU PC :** non démontré (binaire sans device).  
13. **PDF Android :** extraction partielle démontrée ; pipeline complet non qualifié informationnellement.  
14. **Parité :** insuffisante sur le sous-ensemble PDF.  
15. **Réduction effort :** potentielle sur totaux ; non démontrée pour autonomie Inventory-like.  
16. **Obstacles :** associations, marchand/date, PDF complexes, GPU/warm, corpus B2C, réserve ATI/Qwen3.  
17. **Trajectoire :** reconnecter Android (warm+PDF) ; enrichir associations/marchand/date ; build GPU optionnel ; corpus retail moins biaisé ; figer ensuite une config avant indep large.

---

## 11. Conclusions séparées

| Axe | Verdict |
|---|---|
| Maturité informationnelle intégrale | **Insuffisante** hors totaux |
| Identification des biens | **Prototype / insuffisante** |
| Associations | **Insuffisantes** |
| Généralisation réelle (ATI) | **Partielle** (totaux) ; biais ATI |
| Exploitation autonome | **Non démontrée** au niveau document |
| Orchestration intégrale | **Pas encore bénéfique** vs gen complète |
| Perf PC/Android | PC ~128 s/doc ; Android PDF extract rapide ; gen/warm incomplets |
| Moteur embarqué PDF | **Prometteur partiel** |
| Réduction effort humain | **Promesse non tenue** sans fiabilité large |
| Suffisance statistique | **Non** (n=8, ATI biaisé) |
| Commercial | Réserves ATI + Qwen3 inchangées |
| Poursuite recherche | **Justifiée** |

---

## 12. Livrables

- `C19_ATI_LEGAL_DECISION.json`, `corpus_ati/`  
- `C19_INTEGRAL_*.json`, `C19_DET_BASELINE_ATI.json`  
- `C19_CAPABILITY_MAP.json`, `C19_HUMAN_EFFORT.json`  
- `C19_ANDROID_PDF_PIPELINE.json`, `c19_pdf_extract_android.c`, `c19_android_pdf_pipeline.py`  
- `C19_GPU_ACCEL_STATUS.json`, `C19_LEGAL_COMMERCIAL_REGISTRY.json`, `C19_OWNER_REQUEST.md`  
- Réf. C18 sous `results_c19/refs/`  
- Ce rapport

---

**Fin du mandat C19.** Attendre la décision du propriétaire avant tout nouveau cycle.
