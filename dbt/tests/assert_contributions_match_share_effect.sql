-- The road-user mix and within-group effects must sum to the KSI-share effect.
-- Passes when it returns 0 rows.

with contributions as (

    select sum(mix_effect + within_group_effect) as total_effect
    from {{ ref('mart_road_user_contributions') }}

)

select *
from contributions
cross join {{ ref('mart_decomposition') }}
where abs(total_effect - ksi_share_effect) > 0.01
