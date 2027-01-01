-- The headline period metrics must match the phase 0 audit (severity_mix.csv).
-- Passes when it returns 0 rows.

with actual as (

    select * from {{ ref('mart_period_metrics') }}

),

expected (period, fatal, serious, slight, total_casualties, ksi_casualties) as (

    values
        ('2013-2015', 210, 2141, 25961, 28312, 2351),
        ('2023-2025', 196, 2885, 20277, 23358, 3081)

)

select e.*
from expected e
left join actual a using (period)
where a.period is null
   or a.fatal <> e.fatal
   or a.serious <> e.serious
   or a.slight <> e.slight
   or a.total_casualties <> e.total_casualties
   or a.ksi_casualties <> e.ksi_casualties
