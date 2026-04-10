{{
    config(
        materialized='view',
        tags=['hospital', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_hours_hist') }}
)

select * from source





