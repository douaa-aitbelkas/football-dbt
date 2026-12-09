{{ config(materialized='table') }}

with shootouts as (
    select distinct match_date, home_team, away_team
    from {{ ref('stg_shootouts') }}
)

select
    m.match_key,
    d.date_key,
    ht.team_key                              as home_team_key,
    aw.team_key                              as away_team_key,
    t.tournament_key,
    l.location_key,
    m.home_score,
    m.away_score,
    m.total_goals,
    m.goal_difference,
    cast(m.result = 'H' as int)              as is_home_win,
    cast(m.result = 'D' as int)              as is_draw,
    cast(m.result = 'A' as int)              as is_away_win,
    cast(m.is_neutral as int)                as is_neutral,
    cast(s.match_date is not null as int)    as has_shootout,
    e.home_elo_pre,
    e.away_elo_pre,
    e.home_elo_post,
    e.away_elo_post,
    e.home_expected_score
from {{ ref('int_matches') }} m
join {{ ref('int_match_elo') }} e   on e.match_key = m.match_key
join {{ ref('dim_date') }} d        on d.full_date = m.match_date
join {{ ref('dim_team') }} ht       on ht.team_name = m.home_team
join {{ ref('dim_team') }} aw       on aw.team_name = m.away_team
join {{ ref('dim_tournament') }} t  on t.tournament_name = m.tournament
join {{ ref('dim_location') }} l    on l.city = coalesce(m.city, 'Inconnue')
                                   and l.country = coalesce(m.country, 'Inconnu')
left join shootouts s
       on s.match_date = m.match_date
      and s.home_team = m.home_team
      and s.away_team = m.away_team
