-- Road-user decomposition of the KSI-share effect, one row per road-user group.
-- For each group g in each period:
--   s_g = KSI casualties in group / total casualties in group
--   w_g = total casualties in group / total casualties in period
-- Effects (relative to the 2013-2015 baseline s0_g, using the latest T1):
--   mix effect          = T1 * (w1_g - w0_g) * s0_g
--   within-group effect = T1 * w1_g * (s1_g - s0_g)
-- The sum of both effects across groups equals the KSI-share effect.

with casualties as (

    select * from {{ ref('int_casualties') }}
    where period in ('2013-2015', '2023-2025')

),

period_totals as (

    select
        period,
        count(*)                                                        as total_casualties
    from casualties
    group by period

),

group_totals as (

    select
        period,
        road_user_group,
        count(*)                                                        as total_casualties,
        sum(case when is_ksi then 1 else 0 end)                         as ksi_casualties
    from casualties
    group by period, road_user_group

),

group_metrics as (

    select
        g.road_user_group,
        g.period,
        g.ksi_casualties::numeric / g.total_casualties                  as s_g,
        g.total_casualties::numeric / t.total_casualties                 as w_g
    from group_totals g
    inner join period_totals t
        on t.period = g.period

),

pivoted as (

    select
        road_user_group,
        max(case when period = '2013-2015' then s_g end)                as s0,
        max(case when period = '2013-2015' then w_g end)                as w0,
        max(case when period = '2023-2025' then s_g end)                as s1,
        max(case when period = '2023-2025' then w_g end)                as w1
    from group_metrics
    group by road_user_group

),

t1 as (

    select max(total_casualties)::numeric as total_1
    from period_totals
    where period = '2023-2025'

)

select
    p.road_user_group,
    p.w0,
    p.w1,
    p.s0,
    p.s1,
    t1.total_1 * (p.w1 - p.w0) * p.s0                                   as mix_effect,
    t1.total_1 * p.w1 * (p.s1 - p.s0)                                   as within_group_effect
from pivoted p
cross join t1
order by within_group_effect desc
