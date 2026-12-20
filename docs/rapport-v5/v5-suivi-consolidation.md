# V5 — Suivi de consolidation : réserves transférées de V4 et 4.1

**Établi le :** 19 décembre 2026, par la clôture officielle de V4 ([rapport](../rapport-v4.1/v4.1-ref-cloture-v4-reference-v5.md))  
**Rôle :** registre vivant des réserves, imperfections et qualifications ouvertes héritées de V4 et de 4.1, à suivre pendant l'implémentation V5. Les mandats V5 l'actualisent quand ils lèvent, qualifient ou reclassent une entrée.  
**Ce registre n'a pas d'autorité normative.** Le fonctionnement attendu reste défini par le [référentiel permanent](../inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md). La clôture de V4 ne résout aucune entrée : chacune conserve l'état qu'elle avait à la clôture.

**Lecture des colonnes :**

- **Bloquant :** effet sur l'implémentation V5. « Non » signifie que l'entrée ne retarde ni E1 ni les étapes suivantes. Une échéance indique l'étape qu'elle conditionne.
- **Références :** `RT1` à `RT3`, `E0` à `E8` et §13 renvoient à [V5-REF-07](v5-ref-07-conception-technique-analyse.md).

## 1. Réception et qualification sur appareil

| N° | Réserve | Provenance | État à la clôture | Conséquence observable | Bloquant |
|---|---|---|---|---|---|
| S-01 | Aucune livraison 4.1 n'a été réceptionnée par le propriétaire | Registre `INDEX.md` §6.6 (V4-REF-11 à `v4.1-ref-aud-01-c1`) | Non réceptionné | La conformité sur appareil des comportements livrés n'est pas établie au niveau « réception utilisateur » | Non. Réception possible sur toute livraison cumulative V5 |
| S-02 | Profils : choix initial, changement de profil, notifications des deux profils, Vu / Reporter / Consulter application arrêtée, sauvegarde et restauration du profil actif | `v4.1-ref-aud-01-c1` §7.1 et addendum §11 | Tests (`profiles_test`, test natif `ReminderSqliteBridgeTest`) ; 14220 installé ; registre Domestique seul observé en lecture ; choix initial non confirmé | L'isolement des profils, dont dépendent les racines documentaires d'Analyse et la réception (E6), n'est prouvé que par tests | Non pour E1 à E5. À qualifier avant E6 et en E8 |
| S-03 | Harmonisation des dialogues (`MSG-02`) jamais installée | Ajustement non numéroté, postérieur à 14220 | Compilé (APK debug de la clôture), tests ciblés et suite complète ; non installé | Le format unique des dialogues n'a jamais été vu sur l'appareil | Non. Première livraison V5 installée |
| S-04 | Capitalisation sélective, bulle temporaire (`LIN-01`, `MSG-01`) et Paramètres réorganisés : présence dans 14219 et 14220 **déduite** de la chronologie, non vérifiée | Corrections V4.1-REF-22 ; `v4.1-ux-aud-01-c1` | Tests ; compilés à la clôture ; observation sur appareil absente | Rendu et parcours des Paramètres non observés | Non |
| S-05 | Qualification physique des livraisons 14206 à 14208 (accessibilité des chemins, fiches, rappel dans la fiche Action `FIC-04`) | V4-REF-14-C1, V4-REF-15, V4-REF-15-C1 | Installées avec 14210 ; non observées | Comportements prouvés par tests seulement | Non |
| S-06 | Brouillons et notifications non qualifiés physiquement ; délivrance réelle des rappels partiellement observée (D09-34, E-01 ouverts) | V4-REF-11 à V4-REF-13-C1 | Tests ; une délivrance observée (`14201`) | Fiabilité de la délivrance sous restrictions d'arrière-plan non établie | Non |

## 2. Imperfections de persistance relevées par V5-REF-07 (§13)

| N° | Imperfection | Provenance | État | Conséquence observable | Bloquant |
|---|---|---|---|---|---|
| S-10 | `deleteNodePermanently` efface les fichiers des documents du bien supprimé | V5-REF-07 §13 (code 4.1) | Comportement présent | Une suppression pour erreur perd les factures ; contraire au patrimoine documentaire partagé d'Analyse | Non. À traiter en E1 / E4 (conservation à la suppression) |
| S-11 | Aucun balayage des fichiers promus devenus orphelins (seuls les temporaires sont balayés) | V5-REF-07 §13 | Comportement présent | Espace disque occupé par des fichiers sans référence | Non |
| S-12 | Suppression d'un besoin partiellement acquis : `purchase_events` supprimés en cascade | V5-REF-07 §13 | Comportement présent | Historique d'achat perdu ; reprise d'Analyse incomplète pour ces achats | Non. À examiner avant la reprise (E2) |
| S-13 | Portée du prix payé (unitaire ou total) non spécifiée (RT3) | V5-REF-07 §13 et §15.1 | Ambiguïté ouverte | Montants repris marqués incertains pour les quantités supérieures à 1 | Non. Signalé dans les données reprises |
| S-14 | Atomicité de la migration au schéma 26 et rejeu sur copie de la base réelle (RT2) | V5-REF-07 §15.1 | À prouver | Base partiellement migrée ou documents inaccessibles sur l'appareil | **Oui pour l'installation sur l'appareil** (E1 / E8), pas pour le développement |

## 3. Arbitrages et divergences restant ouverts

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-20 | Arbitrages `OUV-01`, `OUV-02`, `OUV-04`, `OUV-06`, `OUV-08`, `OUV-09`, `Q5`, `Q6`, `X2`, `X3` | Référentiel, section 21 | **Ouverts**, non tranchés par la clôture | Comportements correspondants gardés en l'état ; décision du propriétaire requise | Non |
| S-21 | Divergences `D09-nn` non closes : D09-16 et D09-17 (lié à `OUV-05`), D09-26 à D09-31 (rédactionnelles ou arbitrages), D09-34 et E-01 ; entrées « NQ » en attente de qualification physique | [`registre-divergences.md`](../rapport-v4.1/_v4-ref-09/registre-divergences.md) | Dernier suivi du registre : V4-REF-15-C1. Certaines lignes antérieures sont dépassées par des corrections ultérieures, par exemple D09-18 couverte par V4-REF-13-C1 | Registre à consolider avant de s'y fier ligne à ligne | Non |
| S-22 | Annexe A du référentiel : confrontation code / norme | Référentiel, Annexe A | Divergences consignées, non toutes levées | Écarts connus entre code et norme | Non |
| S-23 | Normalisation de 0 $ à la restauration : correction réalisée par V4.1-REF-22 ; mandat distinct annoncé par V4-REF-21 | V4-REF-21, V4.1-REF-22 | Réalisée et testée ; non observée sur une restauration réelle | — | Non |

## 4. Dettes documentaires et techniques mineures

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-30 | Aide : actualisation A7 reportée (seule la partie profils est faite) | `v4.1-ux-aud-01-c1`, `v4.1-ref-aud-01-c1` §7.9 | Ouverte | Textes d'aide partiellement décalés des Paramètres réorganisés | Non |
| S-31 | Analyse statique : 1 avertissement (`unnecessary_cast`, `backup_payload.dart:326`) et 12 informations | Clôture V4 | Inchangé depuis `v4.1-ref-aud-01-c1` | Aucune erreur ; hygiène | Non |
| S-32 | Test `profiles_test` « base disparue » : échec intermittent au nettoyage (`Directory.delete`, errno 145) sous la charge de la suite complète sur Windows | Clôture V4 (1 occurrence sur 2 suites, 0 sur 3 exécutions isolées) | Test métier réussi ; nettoyage fragile | Faux négatif possible de la suite complète | Non |
| S-33 | Profils : limites 3 à 8 de `v4.1-ref-aud-01-c1` §7 (fiche de consultation bloquant le changement, libellés après création des deux profils, file native d'un profil non ouvert, avertissement d'orientation à la restauration, agrégation horodatée de la cloche non testée) | `v4.1-ref-aud-01-c1` §7 | Limites assumées | Voir le rapport | Non |
| S-34 | Nom de personne subsistant dans l'historique publié de C21 | V5-REF-06 | Réécriture d'historique interdite | Donnée personnelle dans l'historique public | Non (décision du propriétaire) |
| S-35 | Mise à jour de `.cursor/rules/inventory-project.mdc` §11 au cycle V5 (règles de nommage `rapport-v5/` des mandats d'implémentation, identifiants) | Clôture V4 | §11 actualisé au minimum (cycle 4.1 clos, référence V5) | Conventions des mandats V5 à préciser par le propriétaire | Non |
