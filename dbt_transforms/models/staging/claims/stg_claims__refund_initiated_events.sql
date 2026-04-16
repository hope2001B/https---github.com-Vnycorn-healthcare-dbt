{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'refund_initiated_events') }}
),
renamed as (
    select
        event_id,
        order_id             as appointment_id,
        refund_amount,
        reason,
        initiated_by,
        event_timestamp
    from source
)

select * from renamed






