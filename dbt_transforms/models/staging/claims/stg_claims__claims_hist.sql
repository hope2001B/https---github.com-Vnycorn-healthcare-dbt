{{
    config(
        materialized='view',
        tags=['claims', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'payments_hist') }}
)

select * from source






