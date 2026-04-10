{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_cuisines') }}
)

select * from source





