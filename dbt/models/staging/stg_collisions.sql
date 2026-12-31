-- Clean, typed view of raw.collisions, one row per collision.
-- 2013-2014 have a_dcu (district command unit); 2015-2025 have a_district.
-- They are merged into one district column so later models see a single field.

with source as (

    select * from {{ source('raw', 'collisions') }}

),

renamed as (

    select
        source_year::int                          as source_year,
        a_ref                                     as collision_ref,
        a_year::int                               as collision_year,
        a_type                                    as collision_type,
        a_month::int                              as month,
        a_hour::int                               as hour,
        coalesce(a_dcu, a_district)               as district,
        source_file,
        source_sha256
    from source

)

select * from renamed
