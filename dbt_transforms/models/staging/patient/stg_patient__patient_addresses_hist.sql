{{
    config(
        materialized='view',
        tags=['patient', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_addresses_hist') }}
)

select * from source






