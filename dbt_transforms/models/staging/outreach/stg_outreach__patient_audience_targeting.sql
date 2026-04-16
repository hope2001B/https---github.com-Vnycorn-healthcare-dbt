{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'audience_targeting') }}
),
renamed as (
    select
        targeting_id,
        segment_id,
        customer_id          as patient_id,
        added_at,
        removed_at,
        is_active
    from source
)

select * from renamed





