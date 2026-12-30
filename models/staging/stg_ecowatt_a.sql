-- Ancien indice Écowatt (du 16 novembre 2020 au 31 août 2022)
--
-- Une ligne par jour et par région, avec un niveau pour chaque moment de la journée.

select distinct
    `Date`          as date_jour,
    `Code région`   as code_region,
    `Région`        as region,
    Nuit            as niveau_nuit,
    Matin           as niveau_matin,
    `Après-midi`    as niveau_apres_midi,
    Soir            as niveau_soir
from {{ source('electricite_france', 'raw_ecowatt_a') }}
where `Date` is not null
