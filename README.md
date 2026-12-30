# Électricité en France : un réseau sous tension l'hiver, toujours en alerte ?

Chaque hiver, la question revient : le réseau électrique français va-t-il tenir ? Ce projet mesure le nombre de jours où il est réellement sous tension, et son évolution depuis 2012.

Projet individuel réalisé pendant le bootcamp Data Analyst & IA de La Capsule (2026). Ce dépôt en présente la méthode, le code SQL et les résultats.

**[Ouvrir le rapport interactif](https://datastudio.google.com/reporting/ec4ac567-d7bf-462e-8944-3e82e6541be3)** · **[Voir la présentation du projet](https://quaint-moose-a7e.notion.site/lectricit-en-France-Un-r-seau-sous-tension-l-hiver-toujours-en-alerte-4432b9bb930a80918e25cbd0330150a6)**

![Rapport Looker Studio : jours en tension par hiver, heures en tension et part du fossile et des importations](images/rapport_looker_studio.png)

## Résultats clés

- **275 jours en tension** entre janvier 2012 et novembre 2026.
- **L'hiver 2012-2013 est le plus tendu**, avec 45 jours. L'hiver 2025-2026 n'en compte que 3.
- **−62,5 % de jours en tension** entre les hivers 2021-2022 (24 jours) et 2022-2023 (9 jours). Leur nombre est resté bas depuis.
- **Les importations pèsent davantage** : seules en cause dans 36,9 % des jours en tension depuis novembre 2020, contre 7,6 % avant.
- **Deux pics dans la journée** : le matin entre 8 h et 10 h, puis le plus fort vers 19 h.

## Un indicateur construit sur mesure

Faute de définition publique du « jour en tension », j'ai construit la mienne à partir de seuils statistiques.

Une **heure** est en tension si la consommation atteint au moins le 95e percentile des heures d'hiver (environ 79,8 GW) **et** si au moins une de ces conditions est remplie :

- le recours au thermique fossile est élevé (au moins le 90e percentile des heures d'hiver) ;
- la France importe plus d'électricité qu'elle n'en exporte.

Un **jour** est en tension dès qu'il compte au moins une heure en tension.

## Données

- **Consommation et production** : données éCO2mix consolidées et en temps réel (ODRE, Open Data Réseaux Énergies)
- **Alertes** : historique de l'ancien indice Écowatt (du 16 novembre 2020 au 31 août 2022) et du nouveau (depuis le 1er septembre 2022)
- **Période** : du 1er janvier 2012 au 22 novembre 2026
- **Périmètre** : les hivers, du 1er novembre au 31 mars

## De la collecte au rapport

```mermaid
flowchart LR
    A[éCO2mix<br/>Écowatt] --> B[n8n<br/>collecte]
    B --> C[(BigQuery<br/>données brutes)]
    A -->|historique| C
    C --> D[dbt<br/>transformation]
    D --> E[Looker Studio<br/>rapport]
```

1. **Collecte avec n8n** : import des nouvelles données éCO2mix toutes les 30 minutes, et de l'indice Écowatt de la veille une fois par jour.
2. **Stockage dans BigQuery** : quatre tables de données brutes.
3. **Transformation avec dbt**, en trois couches (détail ci-dessous).
4. **Restitution dans Looker Studio** : rapport interactif.

### Les modèles dbt

| Couche | Modèle | Rôle |
|---|---|---|
| Préparation | [`stg_co2mix_tr`](models/staging/stg_co2mix_tr.sql) | Données en temps réel : conversion des colonnes (toutes importées en texte), renommage, retrait des lignes sans date ou sans consommation, des tests d'import et des doublons |
| Préparation | [`stg_co2mix_h`](models/staging/stg_co2mix_h.sql) | Données consolidées : mêmes conversions, retrait des relevés des minutes 15 et 45 (sans consommation) et des doublons |
| Préparation | [`stg_ecowatt_n`](models/staging/stg_ecowatt_n.sql) | Nouvel indice Écowatt : renommage, retrait des tests d'import, résumé de chaque journée en nombre d'heures par niveau d'alerte |
| Préparation | [`stg_ecowatt_a`](models/staging/stg_ecowatt_a.sql) | Ancien indice Écowatt : renommage, retrait des lignes sans date et des doublons |
| Intermédiaire | [`int_co2mix`](models/intermediate/int_co2mix.sql) | Réunion des deux sources éCO2mix et passage à une ligne par heure : maximum pour la consommation et le thermique fossile (fioul, charbon et gaz), moyenne pour les autres mesures |
| Finale | [`mart_ecowatt_jour`](models/marts/mart_ecowatt_jour.sql) | Réunion des deux indices Écowatt et repérage des jours d'alerte : au moins 6 régions au niveau 3 pour l'ancien, couleur du jour de niveau 2 ou plus pour le nouveau |
| Finale | [`mart_tension_heure`](models/marts/mart_tension_heure.sql) | Calcul des seuils et repérage des heures en tension |
| Finale | [`mart_comparaison_alerte_tension`](models/marts/mart_comparaison_alerte_tension.sql) | Passage des heures aux jours en tension, puis comparaison avec les alertes Écowatt |

## Limites

- L'indicateur repose sur mes propres seuils : d'autres choix donneraient un autre nombre de jours. Ce n'est pas une mesure officielle.
- L'hiver 2011-2012 est incomplet, car les données commencent en janvier 2012. Ses 25 jours en tension comptent dans le total de 275, mais il n'apparaît pas dans le graphique par hiver.

## Contenu du dépôt

- `models/` : les modèles dbt, dont [`mart_tension_heure`](models/marts/mart_tension_heure.sql), qui calcule les seuils et repère les heures en tension
- `rapport_electricite_france.pdf` : le rapport au format PDF
- `images/` : l'aperçu du rapport affiché ci-dessus

## Outils

SQL (BigQuery) · dbt · n8n · Looker Studio

## Auteur

Thibault Morlain · [LinkedIn](https://www.linkedin.com/in/thibault-morlain-3a29b5166/) · [Portfolio](https://quaint-moose-a7e.notion.site/Thibault-Morlain-Data-Analyst-Portfolio-4432b9bb930a805ab77cf964a55dd56d)
