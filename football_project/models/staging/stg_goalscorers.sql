select
    cast(date as date)         as match_date,
    home_team,
    away_team,
    team                       as scoring_team,
    scorer,
    cast(minute as int)        as minute,
    cast(own_goal as boolean)  as is_own_goal,
    cast(penalty as boolean)   as is_penalty
from {{ source('raw', 'goalscorers') }}
