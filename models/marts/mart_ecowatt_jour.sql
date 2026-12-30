-- Jours d'alerte Écowatt : réunion de l'ancien et du nouvel indice
--
-- Ancien indice  : niveau le plus haut de la journée pour chaque région ; alerte si au
--                  moins 6 régions (par défaut) atteignent le niveau 3.
-- Nouvel indice  : alerte si la couleur du jour est de niveau 2 ou plus.

with a_par_region as (
    select
        date_jour,
        code_region,
        greatest(
            coalesce(niveau_nuit, 0),
            coalesce(niveau_matin, 0),
            coalesce(niveau_apres_midi, 0),
            coalesce(niveau_soir, 0)
        ) as niveau_max_region
    from {{ ref('stg_ecowatt_a') }}
),

ancien as (
    select
        date_jour,
        'ancien'                                              as signal_source,
        max(niveau_max_region)                                as niveau_max_jour,
        countif(niveau_max_region >= 3)                       as nb_regions_alerte,
        countif(niveau_max_region >= 3) >= {{ var('seuil_regions_alerte', 6) }} as alerte_officielle
    from a_par_region
    group by date_jour
),

nouveau as (
    select
        date_jour,
        'nouveau'                                             as signal_source,
        couleur_du_jour                                       as niveau_max_jour,
        cast(null as int64)                                   as nb_regions_alerte,
        couleur_du_jour >= 2                                  as alerte_officielle
    from {{ ref('stg_ecowatt_n') }}
),

empile as (
    select * from ancien
    union all
    select * from nouveau
)

select
    *,
    extract(month from date_jour) in (11, 12, 1, 2, 3)  as en_hiver,
    case when extract(month from date_jour) >= 11
         then extract(year from date_jour)
         else extract(year from date_jour) - 1 end      as hiver_debut
from empile
