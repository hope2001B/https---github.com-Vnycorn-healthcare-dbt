{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'promo_codes_hist') }}
)

select * from source





