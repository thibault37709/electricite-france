-- Jours en tension et alertes Écowatt : les deux coïncident-ils ?
--
-- Passe des heures aux jours : un jour est en tension dès qu'il compte au moins une
-- heure en tension (seuil P95). Chaque jour est ensuite classé en quatre cas :
-- alerte et tension, alerte sans tension, tension sans alerte, ou calme.

{{ config(materialized='table') }}

with tension_jour as (
    select
        date(heure_locale)                as date_jour,
        any_value(en_hiver)               as en_hiver,
        any_value(hiver_debut)            as hiver_debut,
        count(*)                          as heures,
        countif(tension_p90)              as heures_tendues_p90,
        countif(tension_p95)              as heures_tendues_p95,
        max(consommation_max_mw)          as pic_conso_mw
    from {{ ref('mart_tension_heure') }}
    group by 1
)

select
    t.date_jour,
    t.en_hiver,
    t.hiver_debut,
    t.heures,
    t.heures_tendues_p90,
    t.heures_tendues_p95,
    t.pic_conso_mw,
    e.signal_source,
    coalesce(e.alerte_officielle, false)           as alerte_officielle,
    (t.heures_tendues_p95 > 0)                     as tension_p95_jour,
    case
        when coalesce(e.alerte_officielle, false) and t.heures_tendues_p95 > 0 then 'alerte_et_tension'
        when coalesce(e.alerte_officielle, false)                              then 'alerte_sans_tension'
        when t.heures_tendues_p95 > 0                                          then 'tension_sans_alerte'
        else 'calme'
    end as cas
from tension_jour t
left join {{ ref('mart_ecowatt_jour') }} e
    on e.date_jour = t.date_jour
