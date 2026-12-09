select r.team, r.match_date
from (
    select match_date, home_team as team from {{ ref('stg_results') }}
    union all
    select match_date, away_team as team from {{ ref('stg_results') }}
) r
join {{ ref('stg_former_names') }} f
  on r.team = f.former_name
 and r.match_date between f.start_date and f.end_date
