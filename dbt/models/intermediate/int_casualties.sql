-- One row per casualty, with the groupings the analysis needs.
-- Codes come from the PSNI data guides and the phase 0 audit:
--   severity 1 = fatal, 2 = serious, 3 = slight  -> KSI = 1 or 2
--   c_class  1 driver; 3,4 vehicle passenger; 2,6 motorcycle occupants
--            (2 is pillion passenger); 5 pedestrian; 7 pedal cyclist
-- Both codes are stable in every year (2013-2025), so no year-aware mapping.

with casualties as (

    select * from {{ ref('stg_casualties') }}

),

derived as (

    select
        *,
        severity in ('1', '2') as is_ksi,
        case c_class
            when '1' then 'Vehicle driver'
            when '3' then 'Vehicle passenger'
            when '4' then 'Vehicle passenger'
            when '2' then 'Motorcycle occupants'
            when '6' then 'Motorcycle occupants'
            when '5' then 'Pedestrian'
            when '7' then 'Pedal cyclist'
        end as road_user_group,
        case
            when collision_year between 2013 and 2015 then '2013-2015'
            when collision_year between 2023 and 2025 then '2023-2025'
            else 'other'
        end as period
    from casualties

)

select * from derived
