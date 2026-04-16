{{
    config(
        materialized='view',
        tags=['hospital', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'restaurants_hist') }}
),
renamed as (
    select
        hist_id,
        change_type,
        restaurant_id        as facility_id,
        event_data,
        event_timestamp,
        restaurant_name,
        status,
        commission_rate,
        average_rating,
        changed_fields,
        changed_by,
        valid_from,
        valid_to,
        created_at
    from source
)

select * from renamed





