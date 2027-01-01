-- Primary keys must be unique in every staged table. dbt's built-in unique
-- test only works on single columns, so composite keys use this singular test.
-- Passes when it returns 0 rows.

with duplicates as (

    select 'stg_collisions' as model, source_year::text || '|' || collision_ref as key
    from {{ ref('stg_collisions') }}
    group by 1, 2
    having count(*) > 1

    union all

    select 'stg_casualties', source_year::text || '|' || collision_ref || '|' || casualty_ref
    from {{ ref('stg_casualties') }}
    group by 1, 2
    having count(*) > 1

    union all

    select 'stg_vehicles', source_year::text || '|' || collision_ref || '|' || vehicle_id
    from {{ ref('stg_vehicles') }}
    group by 1, 2
    having count(*) > 1

)

select * from duplicates
