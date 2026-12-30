-- Nouvel indice Écowatt (depuis le 1er septembre 2022)
--
-- Résume les 24 mesures horaires de chaque journée (H0 à H23) en nombre
-- d'heures par niveau d'alerte.

with source as (
    select distinct
        `DATE` as date_jour,
        couleur_du_jour,
        H0, H1, H2, H3, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H16, H17, H18, H19, H20, H21, H22, H23
    from {{ source('electricite_france', 'raw_ecowatt_n') }}
    where `DATE` is not null
)

select
    date_jour,
    couleur_du_jour,
    (select countif(x = 0)      from unnest([H0, H1, H2, H3, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H16, H17, H18, H19, H20, H21, H22, H23]) as x) as nb_heures_niveau_0,
    (select countif(x = 1)      from unnest([H0, H1, H2, H3, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H16, H17, H18, H19, H20, H21, H22, H23]) as x) as nb_heures_niveau_1,
    (select countif(x = 2)      from unnest([H0, H1, H2, H3, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H16, H17, H18, H19, H20, H21, H22, H23]) as x) as nb_heures_niveau_2,
    (select countif(x = 3)      from unnest([H0, H1, H2, H3, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H16, H17, H18, H19, H20, H21, H22, H23]) as x) as nb_heures_niveau_3,
    (select countif(x is null)  from unnest([H0, H1, H2, H3, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H16, H17, H18, H19, H20, H21, H22, H23]) as x) as nb_heures_vides
from source
