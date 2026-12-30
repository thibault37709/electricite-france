# Électricité en France : un réseau sous tension l'hiver, toujours en alerte ?

Chaque hiver, la question revient : le réseau électrique français va-t-il tenir ? Ce projet mesure le nombre de jours où il est réellement sous tension, et son évolution depuis 2012.

Projet individuel réalisé pendant le bootcamp Data Analyst & IA de La Capsule (2026). Ce dépôt en présente la méthode et les résultats.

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

Une **heure** est en tension si la consommation atteint au moins le 95e percentile (environ 79,8 GW) **et** si au moins une de ces conditions est remplie :

- le recours au thermique fossile est élevé (au moins le 90e percentile des heures d'hiver) ;
- la France importe plus d'électricité qu'elle n'en exporte.

Un **jour** est en tension dès qu'il compte au moins une heure en tension.

## Données

- **Source** : ODRE (Open Data Réseaux Énergies), consommation et production heure par heure
- **Période** : du 1er janvier 2012 au 22 novembre 2026
- **Périmètre** : les hivers, du 1er novembre au 31 mars

## Démarche

1. Préparation des données en Python
2. Calcul des seuils, puis des heures et des jours en tension, en SQL dans BigQuery
3. Restitution dans un rapport interactif Looker Studio

## Limites

- L'indicateur repose sur mes propres seuils : d'autres choix donneraient un autre nombre de jours. Ce n'est pas une mesure officielle.
- L'hiver 2011-2012 est incomplet, car les données commencent en janvier 2012. Ses 25 jours en tension comptent dans le total de 275, mais il n'apparaît pas dans le graphique par hiver.

## Contenu du dépôt

- `rapport_electricite_france.pdf` : le rapport au format PDF
- `images/` : l'aperçu du rapport affiché ci-dessus

## Outils

SQL (BigQuery) · Python · Looker Studio

## Auteur

Thibault Morlain · [LinkedIn](https://www.linkedin.com/in/thibault-morlain-3a29b5166/) · [Portfolio](https://quaint-moose-a7e.notion.site/Thibault-Morlain-Data-Analyst-Portfolio-4432b9bb930a805ab77cf964a55dd56d)
