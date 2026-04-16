{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_responses') }}
),
renamed as (
    select
        response_id,
        review_id,
        restaurant_id        as facility_id,
        responder_id,
        response_text,
        status,
        created_at,
        updated_at
    from source
)

select * from renamed





