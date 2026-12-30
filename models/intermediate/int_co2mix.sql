-- Réunion des données éCO2mix consolidées et en temps réel, à raison d'une ligne par heure
--
-- Les données en temps réel ne servent qu'après la dernière date consolidée,
-- pour ne compter aucune période deux fois.
-- Maximum de l'heure pour la consommation et le thermique fossile,
-- moyenne pour les autres mesures.

with cons as (
    select ts_utc, source_jeu, consommation_mw, fioul_mw, charbon_mw, gaz_mw,
           ech_physiques_mw, nucleaire_mw, eolien_mw, solaire_mw, hydraulique_mw
    from {{ ref('stg_co2mix_h') }}
),

tr as (
    select ts_utc, source_jeu, consommation_mw, fioul_mw, charbon_mw, gaz_mw,
           ech_physiques_mw, nucleaire_mw, eolien_mw, solaire_mw, hydraulique_mw
    from {{ ref('stg_co2mix_tr') }}
    where ts_utc > (select max(ts_utc) from cons)
),

empile as (
    select * from cons
    union all
    select * from tr
),

avec_heure as (
    select *, timestamp_trunc(ts_utc, hour) as heure_utc
    from empile
)

select
    heure_utc,
    datetime(heure_utc, 'Europe/Paris')                     as heure_locale,
    extract(month from datetime(heure_utc, 'Europe/Paris')) as mois_local,
    any_value(source_jeu)                                   as source_jeu,
    count(*)                                                as nb_pas,
    max(consommation_mw)                                    as consommation_max_mw,
    max(coalesce(fioul_mw, 0) + coalesce(charbon_mw, 0) + coalesce(gaz_mw, 0)) as thermique_fossile_max_mw,
    avg(ech_physiques_mw)                                   as ech_physiques_moy_mw,
    avg(nucleaire_mw)                                       as nucleaire_moy_mw,
    avg(eolien_mw)                                          as eolien_moy_mw,
    avg(solaire_mw)                                         as solaire_moy_mw,
    avg(hydraulique_mw)                                     as hydraulique_moy_mw
from avec_heure
group by heure_utc
