{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'page_views') }}
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        page_name,
        referrer_url,
        timestamp,
        view_id,
        page_url,
        time_on_page_seconds,
        scroll_depth_percent
    from source
)

select * from renamed







