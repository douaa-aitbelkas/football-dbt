{{ config(materialized='table') }}

select
    row_number() over (order by tournament)  as tournament_key,
    tournament                               as tournament_name,
    tournament_category                      as category,
    tournament_category <> 'Amical'          as is_official
from (
    select distinct tournament, tournament_category
    from {{ ref('int_matches') }}
)
