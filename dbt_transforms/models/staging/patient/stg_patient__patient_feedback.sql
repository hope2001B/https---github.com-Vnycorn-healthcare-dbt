{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_feedback') }}
)

select * from source






