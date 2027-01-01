-- Monthly descriptive series, all years: one row per year-month (156 rows).
-- The month lives on the collision, so casualties are joined back to
-- stg_collisions on the collision key to get it. Every collision has at least
-- one casualty, so counting distinct collision_ref gives the collision count.

with casualties as (

    select * from {{ ref('int_casualties') }}

),

collisions as (

    select * from {{ ref('stg_collisions') }}

),

joined as (

    select
        c.collision_ref,
        c.collision_year,
        col.month,
        c.is_ksi
    from casualties c
    inner join collisions col
        on col.source_year = c.source_year
        and col.collision_ref = c.collision_ref

),

aggregated as (

    select
        collision_year,
        month,
        count(distinct collision_ref)                                   as collisions,
        count(*)                                                        as casualties,
        sum(case when is_ksi then 1 else 0 end)                         as ksi_casualties
    from joined
    group by collision_year, month

)

select
    make_date(collision_year, month, 1)                                 as month_start,
    collision_year,
    month,
    collisions,
    casualties,
    ksi_casualties,
    ksi_casualties::numeric / casualties                               as ksi_share
from aggregated
order by month_start
