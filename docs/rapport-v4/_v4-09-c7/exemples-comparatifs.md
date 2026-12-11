# Exemples comparatifs — avant / après V4-09-c7

## Lexique (gagnant dictionnaire)

| Terme | Avant (first-wins / conflit) | Après (boost-max + prefer) |
|---|---|---|
| bacon | `meat` | `bacon` |
| banane | `fruit` | `lu_banana` |
| bibliothèque | `library_books` | `bookshelf` |
| batterie | `battery` (OK) / risque guitar | `battery` renforcé |
| jardin d'hiver | `greenhouse` vs `conservatory` | `greenhouse` seul |
| perceuse / cafetière / chargeur | déjà corrigés c5–c6 | conservés |

## Graphique (overrides)

| Clé | Avant c7 | Après c7 |
|---|---|---|
| `volleyball_ball` | `circle.svg` | `volleyball.svg` |
| `soccer_ball` / `basketball` | `circle.svg` | `circle-dot.svg` |
| `tennis_racket` / `badminton_racket` | `circle.svg` | `original/racket.svg` |
| `instrument_drums` | `music.svg` | `drum.svg` |
| `sleeping_pad` | `square.svg` | `rectangle-horizontal.svg` |
| overrides orphelins `car`/`sofa`/`gift`/`directions_bike` | présents hors catalogue | retirés |

## Résolution automatique (non-régression)

Sondage `_v4-09-c7/sondage-resolution-automatique.tsv` : mêmes ancres c5–c6 (29/29 attendus).
