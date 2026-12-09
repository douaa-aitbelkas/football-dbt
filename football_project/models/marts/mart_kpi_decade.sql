{{ config(materialized='table') }}

with match_kpi as (
    select
        d.decade,
        d.decade_label,
        count(*)                                                   as nb_matches,
        avg(f.total_goals)                                         as goals_per_match,
        avg(f.is_draw)                                             as draw_rate,
        avg(case when t.category = 'Amical' then 1.0 else 0.0 end) as friendly_share,
        avg(case when f.is_neutral = 0 then cast(f.is_home_win as double) end) as home_win_rate,
        avg(case when f.is_neutral = 0 then
                (case when f.is_home_win = 1 then 1.0
                      when f.is_draw = 1 then 0.5 else 0.0 end)
                - f.home_expected_score
            end)                                                   as adjusted_home_advantage,
        sum(case when f.is_draw = 0 then 1 else 0 end)             as nb_decisive,
        sum(case when (f.is_home_win = 1 and f.home_elo_pre < f.away_elo_pre)
                   or (f.is_away_win = 1 and f.away_elo_pre < f.home_elo_pre)
                 then 1 else 0 end)                                as nb_upsets
    from {{ ref('fact_match') }} f
    join {{ ref('dim_date') }} d       on d.date_key = f.date_key
    join {{ ref('dim_tournament') }} t on t.tournament_key = f.tournament_key
    group by d.decade, d.decade_label
),

team_points as (
    select d.decade, tm.team, sum(tm.points) as points
    from {{ ref('int_team_match') }} tm
    join {{ ref('dim_date') }} d on d.full_date = tm.match_date
    group by d.decade, tm.team
),

shares as (
    select
        decade, team, points,
        sum(points) over (partition by decade) as total_points
    from team_points
),

concentration as (
    select
        decade,
        count(*)                                        as active_teams,
        sum(power(points * 1.0 / total_points, 2))      as hhi
    from shares
    group by decade
)

select
    k.decade,
    k.decade_label,
    k.nb_matches,
    c.active_teams,
    (k.nb_matches >= 100 and c.active_teams >= 10)      as meets_threshold,
    round(k.goals_per_match, 3)                         as goals_per_match,
    round(k.draw_rate, 4)                               as draw_rate,
    round(k.friendly_share, 4)                          as friendly_share,
    round(k.home_win_rate, 4)                           as home_win_rate,
    case when k.nb_matches >= 100 and c.active_teams >= 10
         then round(k.adjusted_home_advantage, 4) end   as adjusted_home_advantage,
    case when k.nb_matches >= 100 and c.active_teams >= 10
         then round(c.hhi, 5) end                       as hhi,
    case when k.nb_matches >= 100 and c.active_teams >= 10
         then round((c.hhi - 1.0 / c.active_teams) / (1 - 1.0 / c.active_teams), 5) end as hhi_normalized,
    case when k.nb_matches >= 100 and c.active_teams >= 10
         then round(k.nb_upsets * 1.0 / k.nb_decisive, 4) end as surprise_rate
from match_kpi k
join concentration c on c.decade = k.decade
order by k.decade
