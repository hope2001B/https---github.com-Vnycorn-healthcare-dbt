{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_adjustments') }}
),
renamed as (
    select
        adjustment_id,
        driver_id            as provider_id,
        payout_id,
        adjustment_type,
        adjustment_reason,
        description,
        amount,
        approved_by,
        approved_at,
        status,
        created_at
    from source
)

select * from renamed






