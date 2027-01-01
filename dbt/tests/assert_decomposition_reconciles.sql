-- Volume and KSI-share effects must add up to the actual KSI change.
-- Passes when it returns 0 rows.

select *
from {{ ref('mart_decomposition') }}
where abs(reconciliation_diff) > 0.01
