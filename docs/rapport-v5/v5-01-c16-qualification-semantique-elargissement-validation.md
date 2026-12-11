# V5-01-C16 — Qualification sémantique des informations et élargissement de la validation documentaire

**Cycle :** V5-01-C16  
**Date :** 2026-12-09  
**Statut :** Mandat terminé — en attente de décision propriétaire  
**Orientation propriétaire :** B — poursuite recherche, **sans** intégration produit  
**Périmètre :** Laboratoire V5-01 uniquement

---

## 1. Mission et référence

Approfondir la compréhension sémantique des rôles, enrichir la résolution active C15, et élargir la validation indépendante — sans nouvelle campagne de modèles.

Référence : **Qwen3-4B Q4 + normalisation C14 + résolution active** (enrichie C16).

---

## 2. Clarification sémantique des rôles

Taxonomie : `results_c16/C16_ROLE_TAXONOMY.json`.

Distinctions retenues (coexistantes, non exclusives) :

| Rôle Inventory | Signification |
|---|---|
| Sous-total | Somme de lignes avant ajustements finaux |
| Total transactionnel / commande / facture | Total du document générateur (`document_total` C10) |
| Montant payable (libellé) | Peut **nommer** le total transactionnel **ou** un solde — désambiguïsation contextuelle |
| Acompte / paiement | Montant déjà versé |
| Solde restant | Total − paiements |
| Taxes / remises / livraison / pourboire | Composantes |

**Convention C10 :** des libellés comme « Balance due », « amount DUE », « Reste à payer » annotent souvent le **total transactionnel**, pas le solde post-acompte. Le solde restant apparaît comme ligne « Balance » / « Solde » séparée.

Ne pas importer cette convention dans Inventory sans relecture sémantique.

---

## 3. Audit d’annotations — cas t0332 (C15)

| Question | Conclusion |
|---|---|
| Erreur d’interprétation ? | **Oui** — le modèle a pris le sous-total / Total leurre (269,61) |
| Insuffisance résolution C15 ? | **Oui** — « Balance due » mal traité comme total fort |
| Ambiguïté documentaire ? | **Oui** — libellé « Balance due » vs solde 169,91 |
| Annotation valeur incorrecte ? | **Non** — 263,37 = total formule `taxable+taxes+tip` |
| Définition de rôle ? | **Ambiguïté terminologique** générateur ↔ Inventory |

**Politique :** aucune réécriture de la référence historique `document_total`. Overlay sémantique tracé dans `C16_ANNOTATION_AUDIT.json` (order total vs balance remaining).

---

## 4. Enrichissements de résolution (gelés avant eval indep.)

`active_resolve_total_c16` :

- Libellés payable/due → candidats **total transactionnel**
- Distinction **solde restant** vs total
- Conservation C15 : double taxe, sous-total vs total fort, dépôt vs total, hallucination hors texte
- Canal multi-rôles `_monetary_roles` (explicite vs déduit signalé)
- Métriques de relations lignes (q×PU≈montant ; lien libellé–montant)

Config : `C16_FROZEN_CONFIG.json`.  
Jeux C14/C15 **exclus** de la qualification indépendante C16.

---

## 5. Non-régression

| Ensemble | Rôle | Après C16 |
|---|---|---|
| C14 référence n=24 | régression | **100 % / 0 % silencieux** (comme C15) |
| C15 indep n=24 | régression seulement | **100 % / 0 %** ; **t0332 corrigé** (`resolve_subtotal_vs_strong_total`) |

Aucun rejet de total initialement correct sur ces contrôles.

---

## 6. Évaluation indépendante élargie (n=96)

- Seed `20261216` ; 48 eval_struct + 24 wording + 24 probe  
- Disjoint de C11 (n=24) et C15 indep (n=24)  
- IDs : `C16_INDEP_IDS.json`

| Configuration | Exact. | Silencieux | Abstention |
|---|---|---|---|
| Qwen3+norme | 86,5 % (83/96) | 13,5 % | 0 % |
| **+ résolution C16** | **99,0 % (95/96)** | **1,04 % (1/96)** | 0 % |

Contribution : **83 corrects préservés**, **12 silencieux corrigés**, **1 silencieux restant** (t0398), **0 rejet de correct**, **0 abstention ajoutée**.

Latence gen PC moy. ~42 s/doc ; résolution ≪ 1 s. Motorola non connecté.

### Statistique (documents = observations)

| Indicateur | Valeur |
|---|---|
| Exactitude Wilson 95 % | [94,3 % ; 99,8 %] |
| Silencieux Wilson 95 % | [0,18 % ; 5,7 %] |
| Borne sup. unilaterale 95 % silencieux | **4,5 %** |
| Réf. ~299 obs. sans silencieux pour borne ≤1 % | **non atteinte** (n=96, 1 silencieux) |

**Atteinte observée** des 90 % : oui.  
**Démonstration statistique du ≤1 % silencieux** : **non**.

---

## 7. Qualification différenciée (indep. n=96, résolu)

| Catégorie | Résultat | Statut |
|---|---|---|
| Émetteur / date / référence | 100 % | Prometteuse (synth.) |
| Lignes libellés | rappel/préc. ~1,0 | Prometteuse |
| Lignes qté / PU / montant | ~0,95–0,96 | Prometteuse |
| Relations q×PU≈montant | ~0,98 | Prometteuse |
| Lien libellé–montant | ~0,96 | Prometteuse |
| Total document | 99,0 % / 1,04 % sil. | Exactitude forte ; silencieux **non qualifié ≤1 %** |
| Taxes / relations complètes multi-docs | partiel | Annotations / couverture limitées |
| Docs réels | — | **Non démontré** |

Carte : `C16_CAPABILITY_MAP.json`.

---

## 8. Corpus réel

Registre : `C16_REAL_CORPUS_LEGAL_REGISTRY.json`.

- FCC n=2 : réserve recherche ; **pas** de gen C16 ; non retail.  
- ATI : exclu.  
- Docs personnels : non accédés.  
- **Aucun progrès de généralisation réelle générative** ce cycle — obstacles juridiques/représentativité documentés ; démarches propriétaire listées.

---

## 9. Matériel / commercial

- Pas de modèle ajouté ; stockage inchangé (Qwen3 Q4).  
- Orchestration : résolution conditionnelle possible (coût négligeable).  
- Apache + code lab ; **réserve prétrain** maintenue.  
- Registre : `C16_TECH_COMMERCIAL_REGISTRY.json`.

---

## 10. Réponses de clôture

1. **Rôles distingués ?** Clarifiés en labo (taxonomie + overlay) ; compréhension système **partielle** (multi-rôles exposés, pas une ontology Inventory produit).  
2. **Annotations historiques ?** Valeurs C10 `document_total` **cohérentes** ; terminologie payable/due **ambiguë** vs Inventory.  
3. **Nature t0332 ?** Erreur de rôle modèle + trou C15 ; **pas** une valeur gold fausse.  
4. **Enrichissements sans dégradation ?** **Oui** sur contrôles et indep. (0 rejet de corrects ; 12 corrections).  
5. **Relations mieux comprises ?** **Partiellement** — métriques q×PU et lien libellé–montant élevées ; pas une preuve sémantique exhaustive.  
6. **Gains sur ensemble élargi ?** **Oui** — 86,5 %→99,0 %, silencieux 13,5 %→1,04 % (n=96).  
7. **Niveau statistiquement démontrable ?** Exactitude ≥90 % crédible (IC) ; ≤1 % silencieux **non** (borne 4,5 %).  
8. **Capacités indépendantes ?** Identité, lignes, relations arithmétiques légères, norme+résolution — **prometteuses synth.**  
9. **Docs réels ?** **Aucun** progrès génératif.  
10. **Obstacles restants :** silencieux résiduels ; n≪299 ; corpus réel ; sémantique produit vs C10 ; réserve prétrain.  
11. **Trajectoire :** poursuivre la recherche labo (preuve silencieux + réel maîtrisé + sémantique Inventory) ; **pas** d’intégration produit.

---

## 11. Conclusions séparées

| Axe | Verdict |
|---|---|
| Capacités individuelles (identité, lignes, résolution) | **B — conditionnelle recherche** renforcée sur synthétique élargi |
| Système composite complet | **B recherche / non qualifié produit** — exactitude forte, silencieux non certifié ≤1 %, pas de réel |
| Suffisance des preuves | Exactitude : bonne ; silencieux ≤1 % : **insuffisante** ; réel : **absente** |
| Matériel / commercial | Local viable pour expérimentation ; commercial **incomplet** (prétrain, réel) |
| Poursuite recherche | **Justifiée** (orientation B propriétaire) |
| Intégration Inventory | **Non autorisée** / non recommandée |

Distinguer : insuffisance de **preuve/qualification** (n, réel) ≠ effondrement technologique (gains C16 réels sur synthétique).

**Aucun cycle suivant automatiquement.**

---

## 12. Livrables

| Ressource | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c16-qualification-semantique-elargissement-validation.md` |
| Script | `tooling/c16_semantic_eval.py` |
| Taxonomie / audit | `C16_ROLE_TAXONOMY.json`, `C16_ANNOTATION_AUDIT.json` |
| Régression | `C16_REGRESSION_SUMMARY.json` |
| Indépendant n=96 | `C16_INDEP_*.json` |
| Gel | `C16_FROZEN_CONFIG.json` |
| Capacités / droits | `C16_CAPABILITY_MAP.json`, `C16_*_REGISTRY.json` |

---

## Verdict final

**Poursuite recherche justifiée (B).**  
Exactitude indépendante **99 %** (n=96) après résolution sémantique enrichie ; silencieux **1,04 %** observé mais **non démontré ≤1 %** ; généralisation réelle **absente** ; **pas d’intégration produit**. Mandat C16 **terminé**.
