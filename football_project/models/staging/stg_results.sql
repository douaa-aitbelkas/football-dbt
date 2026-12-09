select
    cast(date as date)        as match_date,
    home_team,
    away_team,
    cast(home_score as int)   as home_score,
    cast(away_score as int)   as away_score,
    tournament,
    city,
    country,
    cast(neutral as boolean)  as is_neutral
from {{ source('raw', 'results') }}