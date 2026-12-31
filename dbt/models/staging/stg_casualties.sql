-- Clean, typed view of raw.casualties, one row per casualty.

with source as (

    select * from {{ source('raw', 'casualties') }}

),

renamed as (

    select
        source_year::int                          as source_year,
        a_ref                                     as collision_ref,
        v_id                                      as vehicle_id,
        c_id                                      as casualty_ref,
        a_year::int                               as collision_year,
        c_class,
        c_vtype,
        c_sex                                     as sex,
        c_agegroup                                as agegroup,
        c_sever                                   as severity,
        source_file,
        source_sha256
    from source

)

select * from renamed
