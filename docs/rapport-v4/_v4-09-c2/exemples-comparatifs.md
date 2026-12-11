# V4-09-c2 — Exemples comparatifs (interprétation)

Légende : **Avant** = normalisation / jetons du résolveur antérieur (accents + pluriel approximatif seuls). **Après** = `TitleLinguistics.interpret` (surface étendue). Le titre stocké reste l’original.

| Titre saisi (conservé) | Avant (jetons utiles) | Après (élargissement) | Effet observable |
|---|---|---|---|
| `ordi` | `ordi` (pas de hit dictionnaire mono-mot) | `ordi` → **`ordinateur`** (abréviation productive) | Icône `computer` |
| `percuse sans fil` | `percuse` (inconnu) | **`perceuse`** (DL-1 unique vs lexique domaine) | Icône `construction` |
| `telehone` | `telehone` | **`telephone`** (DL-1 unique) | Icône téléphone |
| `sac de rando 45L` | `rando` | **`randonnee`** (préfixe unique) | Phrase / jeton hiking |
| `L'ordinateur portable` | `l` + `ordinateur`… | clitique **`l'` retiré** → `ordinateur portable` | Icône `laptop` |
| `livres` | `livre` (déjà) | `livres` \| `livre` | Inchangé utile |
| `Câble USB-C 65W` | `cable usb c 65w` | idem ; `USB-C` / chiffres **protégés** (pas de fuzzy) | Icône `cable` |
| `Perceuse DeWalt DCD791` | `dewalt` plié | Marque / référence **protégées** | Pas de dénaturation |
| `Café instantané noisette` | `cafe`… | Accents repliés (déjà) | `local_cafe` |
| `Livre gestiion …` | `gestiion` inchangé | Sans lexique Hunspell chargé : **pas** de réparation `gestion` | Fondations prêtes ; orthographe d’affichage peut compléter si stems prêts |

Sondage exhaustif généré : `sondage-interpretation.tsv`.
