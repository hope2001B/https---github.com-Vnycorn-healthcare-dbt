{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'new_user_insurance_plans') }}
)

select * from source





