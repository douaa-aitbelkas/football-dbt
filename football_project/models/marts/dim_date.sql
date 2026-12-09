{{ config(materialized='table') }}

with dates as (
    select distinct match_date from {{ ref('int_matches') }}
),

bounds as (
    select max(year(match_date)) as max_year from dates
)

select
    cast(strftime(match_date, '%Y%m%d') as int) as date_key,
    match_date                                  as full_date,
    year(match_date)                            as year,
    month(match_date)                           as month,
    quarter(match_date)                         as quarter,
    (year(match_date) // 10) * 10               as decade,
    case
        when (year(match_date) // 10) * 10 + 9 > b.max_year
            then cast((year(match_date) // 10) * 10 as varchar) || '-' || cast(b.max_year as varchar)
        else cast((year(match_date) // 10) * 10 as varchar) || 's'
    end                                         as decade_label
from dates
cross join bounds b
