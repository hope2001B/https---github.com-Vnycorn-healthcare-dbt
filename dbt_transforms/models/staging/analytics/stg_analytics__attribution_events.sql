{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'attribution_events') }}
),
renamed as (
    select
        attribution_id,
        order_id             as appointment_id,
        model_id,
        channel,
        touchpoint_order,
        attribution_weight,
        attributed_revenue,
        created_at
    from source
)

select * from renamed







