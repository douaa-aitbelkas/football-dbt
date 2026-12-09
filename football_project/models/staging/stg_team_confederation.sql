select
    team_name,
    confederation
from {{ ref('team_confederation') }}
