{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'patient_wishlist') }}
),
renamed as (
    select
        wishlist_id,
        customer_id          as patient_id,
        item_type,
        item_id,
        item_name,
        restaurant_id        as facility_id,
        restaurant_name,
        notes,
        notification_enabled,
        created_at
    from source
)

select * from renamed






