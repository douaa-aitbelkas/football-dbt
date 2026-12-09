{{ config(materialized='table') }}

with sides as (
    select
        d.decade, d.decade_label, d.full_date, f.match_key,
        f.home_team_key as team_key,
        f.home_elo_post as elo_post,
        f.is_home_win   as win,
        f.is_draw       as draw,
        f.is_away_win   as loss
    from {{ ref('fact_match') }} f
    join {{ ref('dim_date') }} d on d.date_key = f.date_key

    union all

    select
        d.decade, d.decade_label, d.full_date, f.match_key,
        f.away_team_key,
        f.away_elo_post,
        f.is_away_win,
        f.is_draw,
        f.is_home_win
    from {{ ref('fact_match') }} f
    join {{ ref('dim_date') }} d on d.date_key = f.date_key
),

ranked as (
    select
        *,
        row_number() over (
            partition by decade, team_key
            order by full_date desc, match_key desc
        ) as rn
    from sides
),

summary as (
    select
        decade,
        decade_label,
        team_key,
        count(*)                              as matches,
        sum(win)                              as wins,
        sum(draw)                             as draws,
        sum(loss)                             as losses,
        sum(win) * 3 + sum(draw)              as points,
        max(case when rn = 1 then elo_post end) as end_elo
    from ranked
    group by decade, decade_label, team_key
),

shootout_decade as (
    select team_key, decade,
           count(*) as shootouts_played,
           sum(won) as shootouts_won
    from (
        select d.decade, s.winner_team_key as team_key, 1 as won
        from {{ ref('fact_shootout') }} s
        join {{ ref('fact_match') }} f on f.match_key = s.match_key
        join {{ ref('dim_date') }} d on d.date_key = f.date_key
        union all
        select d.decade, s.loser_team_key, 0
        from {{ ref('fact_shootout') }} s
        join {{ ref('fact_match') }} f on f.match_key = s.match_key
        join {{ ref('dim_date') }} d on d.date_key = f.date_key
    )
    group by team_key, decade
)

select
    sm.decade,
    sm.decade_label,
    t.team_key,
    t.team_name,
    t.confederation,
    sm.matches,
    sm.wins,
    sm.draws,
    sm.losses,
    sm.points,
    round(sm.points * 1.0 / sm.matches, 3)   as points_per_match,
    round(sm.wins * 1.0 / sm.matches, 3)     as win_rate,
    round(sm.end_elo, 1)                     as end_elo,
    coalesce(sh.shootouts_played, 0)         as shootouts_played,
    coalesce(sh.shootouts_won, 0)            as shootouts_won
from summary sm
join {{ ref('dim_team') }} t on t.team_key = sm.team_key
left join shootout_decade sh
       on sh.team_key = sm.team_key and sh.decade = sm.decade
