-- Clean, typed view of raw.vehicles, one row per vehicle involved in a collision.

with source as (

    select * from {{ source('raw', 'vehicles') }}

),

renamed as (

    select
        source_year::int                          as source_year,
        a_ref                                     as collision_ref,
        v_id                                      as vehicle_id,
        a_year::int                               as collision_year,
        v_type,
        source_file,
        source_sha256
    from source

)

select * from renamed
