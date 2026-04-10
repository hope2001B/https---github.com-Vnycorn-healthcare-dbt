{{
    config(
        materialized='view',
        tags=['claims', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'chargebacks_hist') }}
)

select * from source






