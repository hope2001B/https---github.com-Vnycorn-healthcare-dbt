{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_commissions') }}
),
renamed as (
    select
        commission_id,
        restaurant_id        as facility_id,
        order_id             as appointment_id,
        order_amount,
        commission_rate,
        commission_amount,
        commission_type,
        effective_date,
        created_at
    from source
)

select * from renamed





