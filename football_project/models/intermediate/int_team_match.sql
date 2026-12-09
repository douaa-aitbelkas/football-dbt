{{ config(materialized='table') }}

select
    match_key, match_date,
    home_team as team, away_team as opponent, true as is_home,
    home_score as goals_for, away_score as goals_against,
    is_neutral, tournament_category,
    case result when 'H' then 'W' when 'D' then 'D' else 'L' end as team_result,
    case result when 'H' then 3 when 'D' then 1 else 0 end as points
from {{ ref('int_matches') }}

union all

select
    match_key, match_date,
    away_team, home_team, false,
    away_score, home_score,
    is_neutral, tournament_category,
    case result when 'A' then 'W' when 'D' then 'D' else 'L' end,
    case result when 'A' then 3 when 'D' then 1 else 0 end
from {{ ref('int_matches') }}
