{{ config(materialized='table') }}

with base as (
    select
        match_date, home_team, away_team, home_score, away_score,
        tournament, city, country, is_neutral,
        row_number() over (
            partition by match_date, home_team, away_team
            order by home_score, away_score, tournament, city
        ) as match_seq
    from {{ ref('stg_results') }}
)

select
    md5(
        cast(match_date as varchar) || '|' || home_team || '|' || away_team
        || '|' || cast(match_seq as varchar)
    ) as match_key,
    match_date,
    home_team,
    away_team,
    home_score,
    away_score,
    home_score + away_score as total_goals,
    home_score - away_score as goal_difference,
    case
        when home_score > away_score then 'H'
        when home_score < away_score then 'A'
        else 'D'
    end as result,
    tournament,
    case
        when tournament = 'Friendly' then 'Amical'
        when lower(tournament) like '%qualification%' then 'Éliminatoires'
        when tournament = 'FIFA World Cup' then 'Coupe du monde'
        when tournament like '%Nations League%' then 'Ligue des nations'
        when tournament in (
            'Copa América', 'African Cup of Nations', 'AFC Asian Cup',
            'Gold Cup', 'UEFA Euro', 'CONCACAF Championship', 'Oceania Nations Cup'
        ) then 'Compétition continentale'
        else 'Autre compétition'
    end as tournament_category,
    city,
    country,
    is_neutral
from base
