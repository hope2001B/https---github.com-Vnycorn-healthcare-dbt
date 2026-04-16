{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_health_scores') }}
),
renamed as (
    select
        score_id,
        restaurant_id        as facility_id,
        score_date,
        order_volume_score,
        delivery_reliability_score,
        customer_satisfaction_score,
        support_ticket_rate,
        payment_dispute_rate,
        food_quality_score,
        prep_time_score,
        composite_score,
        grade,
        created_at
    from source
)

select * from renamed





