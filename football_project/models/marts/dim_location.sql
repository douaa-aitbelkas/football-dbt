{{ config(materialized='table') }}

select
    row_number() over (order by country, city)  as location_key,
    city,
    country
from (
    select distinct
        coalesce(city, 'Inconnue')    as city,
        coalesce(country, 'Inconnu')  as country
    from {{ ref('int_matches') }}
)
