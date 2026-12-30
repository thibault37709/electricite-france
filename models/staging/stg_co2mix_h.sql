-- Données éCO2mix consolidées : conversion des colonnes et nettoyage
--
-- Les relevés des minutes 15 et 45 n'ont pas de consommation : seules les
-- minutes 0 et 30 sont gardées. Une seule ligne par relevé (doublons écartés).

with source as (
    select * from {{ source('electricite_france', 'mix_h') }}
),

typed as (
    select
        safe_cast(date_heure as timestamp)      as ts_utc,
        perimetre,
        nature,
        safe_cast(consommation as float64)      as consommation_mw,
        safe_cast(prevision_j1 as float64)      as prevision_j1_mw,
        safe_cast(prevision_j as float64)       as prevision_j_mw,
        safe_cast(fioul as float64)             as fioul_mw,
        safe_cast(charbon as float64)           as charbon_mw,
        safe_cast(gaz as float64)               as gaz_mw,
        safe_cast(nucleaire as float64)         as nucleaire_mw,
        safe_cast(eolien as float64)            as eolien_mw,
        safe_cast(solaire as float64)           as solaire_mw,
        safe_cast(hydraulique as float64)       as hydraulique_mw,
        safe_cast(pompage as float64)           as pompage_mw,
        safe_cast(bioenergies as float64)       as bioenergies_mw,
        safe_cast(ech_physiques as float64)     as ech_physiques_mw,
        safe_cast(taux_co2 as float64)          as taux_co2_g_kwh,
        'consolide'                             as source_jeu
    from source
)

select * from typed
where ts_utc is not null
  and consommation_mw is not null
  and extract(minute from ts_utc) in (0, 30)
qualify row_number() over (
    partition by ts_utc, perimetre, nature
    order by (consommation_mw is null)
) = 1
