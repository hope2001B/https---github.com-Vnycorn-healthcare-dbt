{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_ratings') }}
),
renamed as (
    select
        rating_id,
        restaurant_id        as facility_id,
        order_id             as appointment_id,
        customer_id          as patient_id,
        overall_rating,
        food_rating,
        service_rating,
        value_rating,
        delivery_rating,
        packaging_rating,
        accuracy_rating,
        is_verified_purchase,
        created_at,
        updated_at
    from source
)

select * from renamed





