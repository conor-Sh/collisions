-- Headline period metrics: one row per period (2013-2015 and 2023-2025).
-- Other years are kept in int_casualties for robustness checks but excluded here.

with casualties as (

    select * from {{ ref('int_casualties') }}
    where period in ('2013-2015', '2023-2025')

),

aggregated as (

    select
        period,
        count(*)                                                        as total_casualties,
        sum(case when is_ksi then 1 else 0 end)                         as ksi_casualties,
        sum(case when severity = '1' then 1 else 0 end)                 as fatal,
        sum(case when severity = '2' then 1 else 0 end)                 as serious,
        sum(case when severity = '3' then 1 else 0 end)                 as slight
    from casualties
    group by period

)

select
    period,
    fatal,
    serious,
    slight,
    total_casualties,
    ksi_casualties,
    ksi_casualties::numeric / total_casualties                         as ksi_share
from aggregated
order by period
