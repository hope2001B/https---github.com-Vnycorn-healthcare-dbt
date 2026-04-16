{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_performance_hist') }}
),
renamed as (
    select
        hist_id,
        restaurant_id        as facility_id,
        date,
        total_orders,
        gross_revenue,
        average_rating,
        snapshot_type,
        created_at
    from source
)

select * from renamed





