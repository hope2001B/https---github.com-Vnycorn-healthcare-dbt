{{
    config(
        materialized='view',
        tags=['hospital', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'restaurants_hist') }}
)

select * from source





