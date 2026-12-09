select
    cast(date as date) as match_date,
    home_team,
    away_team,
    winner             as winner_team,
    first_shooter      as first_shooter_team
from {{ source('raw', 'shootouts') }}
