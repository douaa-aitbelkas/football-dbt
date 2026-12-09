{{ config(materialized='table') }}

select
    m.match_key,
    w.team_key   as winner_team_key,
    lo.team_key  as loser_team_key
from {{ ref('stg_shootouts') }} s
join {{ ref('int_matches') }} m
  on m.match_date = s.match_date
 and m.home_team = s.home_team
 and m.away_team = s.away_team
join {{ ref('dim_team') }} w
  on w.team_name = s.winner_team
join {{ ref('dim_team') }} lo
  on lo.team_name = case when s.winner_team = m.home_team then m.away_team else m.home_team end
