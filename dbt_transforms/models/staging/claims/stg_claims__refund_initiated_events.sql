{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'refund_initiated_events') }}
)

select * from source






