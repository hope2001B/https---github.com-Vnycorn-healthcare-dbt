{{
    config(
        materialized='view',
        tags=['hospital', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_hours_hist') }}
),
renamed as (
    select
        hist_id,
        restaurant_id        as facility_id,
        day_of_week,
        open_time,
        close_time,
        change_type,
        changed_by,
        valid_from,
        valid_to,
        created_at
    from source
)

select * from renamed





