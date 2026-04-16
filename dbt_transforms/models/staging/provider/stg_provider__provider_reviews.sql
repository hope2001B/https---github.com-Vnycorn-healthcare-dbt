{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_reviews') }}
),
renamed as (
    select
        review_id,
        driver_id            as provider_id,
        rating_id,
        order_id             as appointment_id,
        customer_id          as patient_id,
        review_text,
        sentiment,
        is_public,
        response_text,
        responded_at,
        flagged,
        flag_reason,
        created_at
    from source
)

select * from renamed






