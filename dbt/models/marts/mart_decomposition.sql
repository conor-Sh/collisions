-- Decomposition of the change in KSI casualties between 13/15 and 23/25.
-- T = total casualties, K = KSI casualties, S = K / T
-- Since K = T * s:
--  volume_effect = (T1 - T0) * s0: how KSI would change from casualty volume alone
--  ksi_share_effect = (s1 - s0) * T1: how KSI would change from KSI-share drift alone
-- The effects add to the actual KSI change

with period_metrics as (
    select * from {{ ref('mart_period_metrics') }}
),

pivoted as (
    select
        (select total_casualties from period_metrics where period = '2013-2015') as t0,
        (select ksi_share        from period_metrics where period = '2013-2015') as s0,
        (select ksi_casualties   from period_metrics where period = '2013-2015') as k0,
        (select total_casualties from period_metrics where period = '2023-2025') as t1,
        (select ksi_share        from period_metrics where period = '2023-2025') as s1,
        (select ksi_casualties   from period_metrics where period = '2023-2025') as k1
)

select
    t0, s0, k0, t1, s1, k1,
    (t1 - t0) * s0                              as volume_effect,
    t1 * (s1 - s0)                              as ksi_share_effect,
    k1 - k0                                     as total_ksi_change,
    (t1 - t0) * s0 + t1 * (s1 - s0) - (k1 - k0) as reconciliation_diff
from pivoted