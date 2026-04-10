{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_certifications_earned') }}
)

select * from source







