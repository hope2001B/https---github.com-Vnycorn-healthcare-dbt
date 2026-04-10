{{
    config(
        materialized='view',
        tags=['provider', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_compensation_hist') }}
)

select * from source






