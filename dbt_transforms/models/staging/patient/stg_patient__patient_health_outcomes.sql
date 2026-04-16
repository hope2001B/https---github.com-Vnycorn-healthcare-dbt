{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'patient_lifetime_value') }}
),
renamed as (
    select
        clv_id,
        customer_id          as patient_id,
        total_orders,
        total_spend,
        average_order_value,
        order_frequency_days,
        first_order_date,
        last_order_date,
        predicted_ltv,
        ltv_segment,
        churn_probability,
        days_since_last_order,
        calculated_at,
        created_at,
        updated_at
    from source
)

select * from renamed






