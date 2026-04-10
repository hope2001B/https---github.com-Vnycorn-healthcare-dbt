{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'claim_attempts') }}
)

select * from source






