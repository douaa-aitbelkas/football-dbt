{{ config(materialized='table') }}

with teams as (
    select home_team as team_name from {{ ref('int_matches') }}
    union
    select away_team as team_name from {{ ref('int_matches') }}
),

former as (
    select
        current_name,
        string_agg(former_name, ', ' order by former_name) as former_names
    from {{ ref('stg_former_names') }}
    group by current_name
)

select
    row_number() over (order by t.team_name)     as team_key,
    t.team_name,
    f.former_names,
    coalesce(c.confederation, 'Non rattachée')   as confederation
from teams t
left join {{ ref('stg_team_confederation') }} c on t.team_name = c.team_name
left join former f on t.team_name = f.current_name
