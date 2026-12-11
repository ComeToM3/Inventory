# V5-01-C9 — Qualification des données et corpus d'apprentissage informationnel maîtrisé

**Date :** 8 décembre 2026  
**Nature :** infrastructure de données + première expérimentation d’apprentissage — **C4 figé**, **ATI exclu de l’entraînement commercial**, **pas d’Android**, **pas de V5-02/V5-03**, **pas de commit/push**  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`

---

## Verdict

### **Données maîtrisées : oui (synthétiques). Apprentissage spécialisé : capacité mesurable sur ces données. Transfert vers documents réels ATI : non démontré. Corpus historique ATI : non admissible pour l’entraînement commercial sans clarification juridique.**

| Actif C9 | Statut |
|---|---|
| Registre de droits des sources | Produit |
| Générateur documentaire exécutable | Produit (225 PDF + oracles multi-rôles) |
| Corpus train/dev/eval maîtrisé | Produit (120 / 45 / 60 ; familles eval disjointes) |
| Validation annotations | **100 %** cohérentes (relations totales) |
| Apprentissage local (logistic multi-rôles) | Exécuté — gain sur eval synthétique |
| Transfert ATI (scientifique seulement) | **Aucun gain** vs C4 |

Les objectifs 90 % / 1 % **ne sont pas** atteints sur structures inconnues ni sur documents réels. Ce n’était pas une obligation de résultat C9.

---

## 1. Mission

Passer de l’essai de mécanismes d’interprétation (C1–C8) à la **constitution de ressources d’apprentissage** juridiquement maîtrisées, annotées multi-rôles et reproductibles.

Références : Blueprint V5 ; V5-00-C1/C2 ; C1–C8 ; `CORPUS.md` (real_public).

---

## 2. Qualification juridique des données

Registre : `results_c9/C9_DATA_RIGHTS_REGISTRY.json`.  
**Ceci n’est pas un avis juridique.**

### Distinctions appliquées

Accessibilité publique ≠ liberté d’exploitation · accès ATI ≠ licence d’apprentissage commercial · licence modèle ≠ licence données · anonymisation ≠ acquisition de droits · annotations ≠ droits sur les sources.

### Classification synthétique

| Source | Recherche / évaluation interne | Entraînement commercial | Redistribution corpus |
|---|---|---|---|
| **Synthétique C9 Inventory** | Compatible | **Compatible** | Compatible si Inventory publie |
| Synthétique C1 pdf_text | Compatible | Compatible | Idem |
| **ATI Québec / factures tiers publiées** | Conditionnel (usage lab actuel) | **Insuffisamment établi** | Non sans autorisation |
| CORD v2 (CC BY 4.0) | OK + attribution | OK + attribution | OK + attribution — **mais images/OCR** |
| Jeux CC BY-NC | — | **Incompatible** | — |
| Documents propriétaire / utilisateurs avec droits | Si accord | Si accord | Selon accord |

### Fondements ATI (sources officielles)

- Loi A-2.1 art. 12 : droit d’accès **sous réserve** de la propriété intellectuelle.  
- [quebec.ca/droit-auteur](https://www.quebec.ca/droit-auteur) : interdiction de reproduire / télécharger / stocker / adapter les contenus gouvernementaux **sans autorisation préalable**.  
- Les factures de commerçants inclus dans des dossiers ATI restent des œuvres de tiers ; la publication ATI ne transfère pas automatiquement un droit d’entraînement commercial à Inventory.

**Décision C9 :** ATI **exclu** de tout apprentissage destiné à une exploitation commerciale. Conservé uniquement comme référence scientifique historique / mesure de transfert étiquetée.

Questions à faire valider par un juriste : listées dans le registre (autorisation MCC, droits des tiers, LPRPSP, combinaison CC BY).

---

## 3. Qualification du corpus historique (C1–C8)

| Usage | Statut |
|---|---|
| Preuves scientifiques C2–C8 (évaluation PdfBox, totaux, plafonds) | **Établies** comme historique expérimental |
| Oracles / prédictions dérivés | Valeur scientifique ; droits liés aux sources |
| Intégration dans un actif commercial d’apprentissage | **Non présumée** — droits insuffisamment établis |
| Redistribution hors lab | Non (voir `CORPUS.md`) |

Ne pas confondre « utile pour comprendre les échecs » et « entraînable commercialement ».

---

## 4. Sources maîtrisables — comparaison

| Source | Disponibilité | Diversité | Coût | Annotation | Pérennité commerciale |
|---|---|---|---|---|---|
| Générateur Inventory | Immédiate | Contrôlable (structures/langues/rôles) | Faible (CPU) | Par construction | **Forte maîtrise** |
| Documents Inventory / propriétaire | À obtenir | Réelle | Effort + consentement | Humaine | Forte si droits clairs |
| CORD CC BY | Publique | Reçus ID, image | Attribution | Existante | Compatible licence ; hors périmètre texte actif |
| ATI | Déjà collecté | Réelle mais biaisée | Juridique élevé | Bruit connu | **Faible** sans clearance |

**Orientation :** combinaison **générateur propre** (volume, rôles, reproductibilité) + **documents réels sous droits** (généralisation) — plutôt qu’une source unique.

---

## 5. Générateur documentaire Inventory

| Élément | Contenu |
|---|---|
| Script | `tooling/c9_document_generator.py` |
| Sortie | `assets/corpus/c9_synthetic/` (pdf, text, gold, manifests) |
| Composants | reportlab **BSD** ; polices PDF Helvetica intégrées — pas de marque / template tiers |
| Familles train/dev | `invoice_classic`, `invoice_stacked`, `receipt_compact` |
| Familles eval (disjointes) | `invoice_en_vat`, `invoice_deposit`, `receipt_tip` |
| Volume | **225** documents (120 / 45 / 60) |
| Ambiguïtés | 64 docs avec totaux concurrents (taxes, acomptes, tips, sous-totaux) |
| Annotations | `document_total`, `subtotal`, `tax`, `discount`, `shipping`, `deposit`, `tip`, `line_price`, `unit_price` + relations arithmétiques |

Potentiel d’évolution Blueprint : commerçant, date, référence, lignes, taxes, remises, acomptes — déjà présents dans le schéma d’oracle. Les totaux restent un **indicateur**, pas la finalité.

**Risque :** structures artificielles répétitives — mitigé par familles eval disjointes et paramètres aléatoires, **non éliminé**.

---

## 6. Corpus informationnel expérimental

Validation : `C9_ANNOTATION_VALIDATION.json` — **225/225** cohérents (total = taxable + taxes + tip ; total présent dans le texte).

| Critère | Résultat |
|---|---|
| Exactitude annotations | Par construction + validation relationnelle 100 % |
| Diversité structures | 6 familles ; FR/EN ; CAD/USD/EUR/GBP |
| Couverture rôles | Multi-rôles + cas ambigus |
| Traçabilité | `pdf_sha256`, générateur, seed 20261208, manifeste |
| Fuite train→eval | Familles de layout **disjointes** |
| ATI dans le train | **Non** |

---

## 7. Première expérimentation d’apprentissage

Technologie : classifieur logistique multi-classes bag-of-words sur contextes de montants — **code Inventory**, pas de poids tiers.  
Entraînement : **train synthétique uniquement**.

Artefacts : `C9_LEARNING_SUMMARY.json`, `C9_ROLE_MODEL.json`, détails eval.

### 7.1 DEV synthétique (mêmes familles que le train)

| Approche | Exactitude stricte | Silencieux | Abstention | Rôle (proxy) |
|---|---:|---:|---:|---:|
| Déterministe C8-like | 71,1 % | 0 % | 28,9 % | 77,6 % |
| **Appris** | **95,6 %** | **0 %** | 0 % | **90,2 %** |

### 7.2 EVAL synthétique — familles **inconnues**

| Approche | Exactitude | Silencieux | Abstention | Δ exactitude |
|---|---:|---:|---:|---:|
| Déterministe | 38,3 % | 0 % | 61,7 % | — |
| **Appris** | **58,3 %** | **40 %** | 0 % | **+20 pts** |

Lecture : l’apprentissage apporte une **capacité supplémentaire mesurable** sur données maîtrisées / structures voisines. Sur familles inconnues, il **remplace l’abstention** par un mélange de réussites et d’erreurs silencieuses (surtout cas ambigus : 7 % exactitude / 89 % silencieux).

### 7.3 Transfert ATI HOLD (scientifique — hors apprentissage commercial)

| Approche | Exactitude | Silencieux | Abstention |
|---|---:|---:|---:|
| C4 | 57,3 % | 38,5 % | 4,3 % |
| Déterministe | 15,4 % | 0 % | 84,6 % |
| Appris (synthétique) | 12,0 % | 41,0 % | 0 % |

**Aucune** capacité de transfert vers ATI démontrée. Distinguer :

1. Apprentissage sur données maîtrisées — **oui**.  
2. Généralisation à structures synthétiques inconnues — **partielle**.  
3. Généralisation à documents commerciaux réels — **non démontrée**.  
4. Maturité commerciale — **non**.

---

## 8. Potentiel commercial et pérennité des actifs

| Actif | Maîtrise juridique | Coût | Maintenabilité | Extensibilité | Dépendance externe |
|---|---|---|---|---|---|
| Registre de droits | Processus Inventory | Faible | Haute | Haute | Sources légales publiques |
| Générateur | Haute (œuvre propre) | Faible | Haute | Haute (nouveaux layouts) | reportlab BSD |
| Corpus annoté C9 | Haute | Faible | Régénérable | Haute | Aucune donnée ATI |
| Méthode validation | Haute | Faible | Haute | Haute | — |
| Modèle logistic C9 | Haute | Faible | Moyenne | Limitée | Aucun poids tiers |
| Encodeurs MIT/Apache (C8) | Selon cartes | Empreinte | Moyenne | Haute | Poids + notices |

**Potentiel commercial ≠ maturité technique.** Le générateur et le registre sont les actifs les plus durables à ce stade.

---

## 9. Livrables concrets

| Ressource | Emplacement |
|---|---|
| Registre juridique | `results_c9/C9_DATA_RIGHTS_REGISTRY.json` |
| Générateur | `tooling/c9_document_generator.py` |
| Corpus | `assets/corpus/c9_synthetic/` |
| Apprentissage | `tooling/c9_role_learning.py` |
| Résultats | `results_c9/C9_LEARNING_SUMMARY.json` (+ détails, modèle, validation) |
| Rapport | `docs/rapport-v5/v5-01-c9-qualification-donnees-corpus-apprentissage-maitrise.md` |

Reproductibilité : `python tooling/c9_role_learning.py` (régénère corpus + apprend + évalue).

---

## 10. Réponses aux questions de clôture

### 1. Quelles données pouvons-nous légitimement exploiter pour une techno commerciale ?

**Démontré / documenté :** corpus synthétiques originaux Inventory (C9, et C1 pdf_text).  
**Conditionnel :** documents réels avec cession/autorisation explicite ; corpus CC BY (ex. CORD) avec attribution — hors périmètre texte actif s’il s’agit d’images.  
**Non établi pour l’entraînement commercial :** ATI / factures tiers publiées via organismes publics, sans clearance.

### 2. Usages du corpus historique établis vs incertains ?

**Établis :** évaluation scientifique locale C2–C8.  
**Incertains / non établis :** entraînement commercial, redistribution, commercialisation de poids dérivés.  
Préserver l’historique **sans** l’intégrer à un actif d’apprentissage commercial.

### 3. Pouvons-nous produire nos propres données fiables, diversifiées, reproductibles ?

**Oui.** 225 documents, oracles multi-rôles, validation 100 %, seed et manifeste, familles eval disjointes.

### 4. Le générateur présente-t-il un potentiel technologique durable ?

**Oui comme hypothèse consolidée par prototype.** Maîtrise juridique forte, extensible aux champs Blueprint, coût faible. Reste une **hypothèse de recherche**, pas une architecture produit imposée ; risque de biais synthétique à compenser par des documents réels sous droits.

### 5. Le corpus permet-il un apprentissage informationnel spécialisé ?

**Oui sur le domaine synthétique.** DEV 95,6 % après apprentissage ; eval familles inconnues 58,3 % (+20 pts vs déterministe).

### 6. Une capacité supplémentaire d’interprétation a-t-elle été démontrée ?

**Oui**, relative au déterministe **sur données synthétiques**.  
**Non** sur transfert ATI ; **non** aux seuils 90 %/1 % en généralisation difficile / ambiguë.

### 7. Risques de généralisation synthétique → réel ?

Élevés : libellés, dispositions, bruit OCR absent, multi-colonnes fiscales Amazon, oracles ambigus réels. Mesure ATI : modèle synthétique **≪** C4. Le synthétique prouve l’**infrastructure d’apprentissage**, pas la performance produit.

### 8. Actifs technologiques maîtrisés constitués ?

Registre de droits · générateur · corpus annoté · pipeline train/eval · modèle logistic expérimental · méthode anti-fuite par familles.  
Non constitués : clearance ATI · corpus utilisateur réel · modèle déployable Android · preuve de généralisation réelle.

### 9. Orientation à poursuivre — preuves ?

1. **Étendre le générateur** (diversité, ambiguïtés calibrées, autres champs Blueprint).  
2. **Obtenir des documents réels sous droits** pour un eval/train commercial admissible.  
3. **Ne pas entraîner commercialement sur ATI** tant que les droits ne sont pas clarifiés.  
4. Apprentissage plus riche (features spatiales, encodeur Apache/MIT fine-tuné) **après** données réelles maîtrisées — le logistic C9 montre que l’annotation multi-rôles **apprend**, mais ne transfère pas seul.

Preuves : registre ; corpus 225 ; Δ +20 pts eval synthétique ; échec transfert ATI ; art. 12 Loi A-2.1 + politique droit d’auteur Québec.

---

## Verdict final

**Infrastructure de données maîtrisées établie. Première preuve que des annotations multi-rôles synthétiques enseignent une capacité d’interprétation mesurable. Généralisation réelle et seuils V5-01 non atteints. Corpus ATI historique : scientifique seulement, pas actif d’apprentissage commercial.**

Soumis au propriétaire. **Aucun** engagement automatique de C10, V5-02, Android ou intégration produit.

Mandat C9 **terminé**.
