-- Repérage des heures en tension
--
-- 1. base   : ajoute la saison (hiver = novembre à mars) et l'année de début de l'hiver
-- 2. seuils : calcule les seuils de consommation (P90 et P95) et de thermique fossile
--             (P90 par défaut) sur les seules heures d'hiver
-- 3. marque : compare chaque heure aux seuils
--
-- Le rapport utilise tension_p95 ; tension_p90 est une variante moins stricte.

{{ config(materialized='table') }}

with base as (
    select
        *,
        mois_local in (11, 12, 1, 2, 3) as en_hiver,
        case when mois_local >= 11
             then extract(year from heure_locale)
             else extract(year from heure_locale) - 1 end as hiver_debut
    from {{ ref('int_co2mix') }}
),

seuils as (
    select
        approx_quantiles(consommation_max_mw, 100)[offset(90)]                                  as seuil_conso_p90_mw,
        approx_quantiles(consommation_max_mw, 100)[offset(95)]                                  as seuil_conso_p95_mw,
        approx_quantiles(thermique_fossile_max_mw, 100)[offset({{ var('pct_fossile', 90) }})]   as seuil_fossile_mw
    from base
    where en_hiver
),

marque as (
    select
        b.heure_utc,
        b.heure_locale,
        b.en_hiver,
        b.hiver_debut,
        b.source_jeu,
        b.consommation_max_mw,
        b.thermique_fossile_max_mw,
        b.ech_physiques_moy_mw,
        s.seuil_conso_p90_mw,
        s.seuil_conso_p95_mw,
        s.seuil_fossile_mw,
        b.consommation_max_mw >= s.seuil_conso_p90_mw    as conso_haute_p90,
        b.consommation_max_mw >= s.seuil_conso_p95_mw    as conso_haute_p95,
        b.thermique_fossile_max_mw >= s.seuil_fossile_mw as fossile_haut,
        b.ech_physiques_moy_mw > 0                       as importateur
    from base b
    cross join seuils s
)

select
    *,
    conso_haute_p90 and (fossile_haut or importateur)    as tension_p90,
    conso_haute_p95 and (fossile_haut or importateur)    as tension_p95
from marque
