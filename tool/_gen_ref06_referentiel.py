# -*- coding: utf-8 -*-
"""Generate Inventory permanent functional referential (V4-REF-06). Documentary only."""
from __future__ import annotations

from pathlib import Path

from qualification_paths import qualification_path

OUT = qualification_path("docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md")


def entry(eid: str, name: str, **kw: str) -> str:
    order = [
        ("Finalité", "finalite"),
        ("Besoin", "besoin"),
        ("Justification", "justif"),
        ("Comportement attendu", "comportement"),
        ("Conditions", "conditions"),
        ("Règles et paramètres", "regles"),
        ("États", "etats"),
        ("Exceptions", "exceptions"),
        ("Interactions", "interactions"),
        ("Applicabilité espaces", "espaces"),
        ("Données / persistance", "persistance"),
        ("Critères de conformité observables", "criteres"),
        ("Références", "refs"),
        ("Statut décision", "statut"),
    ]
    lines = [f"### {eid} — {name}", ""]
    for label, key in order:
        lines.append(f"- **{label} :** {kw.get(key, '—')}")
    lines.append("")
    return "\n".join(lines)


def main() -> None:
    p: list[str] = []
    p.append(
        """# Inventory — Référentiel fonctionnel, structurel, graphique et ergonomique permanent

**Statut :** référentiel permanent — norme descriptive du **fonctionnement attendu** selon les décisions en vigueur.  
**Date de constitution :** 17 décembre 2026 · mandat **V4-REF-06**  
**Ne remplace pas :** Philosophie, Principes UX, Fondements scientifiques, blueprints de version, contrats spécialisés — il les **consolide** en catalogue opérable.  
**Ne constitue pas :** preuve de conformité applicative, certification, ni autorisation de développement.

## Comment utiliser ce document

1. Avant un développement : identifier les entrées `ID` concernées et leurs **Interactions** / matrice d’espaces.
2. Après validation utilisateur : actualiser l’entrée ciblée et la section 21 si retrait/remplacement.
3. Pour une vérification cumulative : traiter chaque `ID` comme acquis vérifiable indépendamment.
4. Distinguer toujours : **Attendu (norme)** · **Implémentation (code)** · **Qualification (preuve)** — annexe A.

## Autorité et succession des décisions

| Rang | Source |
|---|---|
| 1 | Décision utilisateur explicite |
| 2 | Contrats courants (`docs/v4-contrats-actions-rappels.md`, clauses encore en vigueur) |
| 3 | Blueprint / référence de version (`invetory-v4.md` Partie I ; `Inventory-v3.md` pour acquis V3 non remplacés) |
| 4 | Documents directeurs (philosophie, UX, fondements) |
| 5 | Rapport de mandat le plus récent **applicable** au périmètre |
| 6 | Code = implémentation, **jamais** norme automatique |

Une décision ultérieure ne remplace une antérieure que dans le **périmètre qu’elle couvre explicitement**. Absence dans le code ≠ retrait volontaire.

## Schéma d’identifiants

Format `<DOMAINE>-<nn>`. Préfixes : `IDN` · `DON` · `ARB` · `TAC` · `BIE` · `STO` · `ACH` · `ACT` · `REL` · `FIC` · `OBJ` · `RAP` · `REC` · `ICO` · `LIN` · `CHR` · `NAV` · `SAU` · `PAR` · `DEM` · `INV` · `RET`/`REP`/`OUV`.

---
"""
    )

    # Domain content loaded from companion data file next to this script
    data = Path(__file__).with_name("_ref06_entries.md")
    if not data.exists():
        raise SystemExit(f"missing {data}")
    p.append(data.read_text(encoding="utf-8"))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    text = "\n".join(p)
    OUT.write_text(text, encoding="utf-8")
    print(f"Wrote {OUT} ({len(text)} chars, {text.count(chr(10))+1} lines)")


if __name__ == "__main__":
    main()
