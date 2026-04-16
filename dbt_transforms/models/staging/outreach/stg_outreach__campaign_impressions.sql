{{
    config(
        materialized='view',
        tags=['outreach', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'ad_impressions') }}
),
renamed as (
    select
        creative_id,
        impression_id,
        customer_id          as patient_id,
        channel,
        timestamp,
        impression_cost,
        platform,
        placement
    from source
)

select * from renamed





