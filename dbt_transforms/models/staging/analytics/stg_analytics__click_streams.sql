{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'click_streams') }}
),
renamed as (
    select
        stream_id,
        session_id,
        customer_id          as patient_id,
        click_sequence,
        total_clicks,
        session_duration_seconds,
        converted,
        created_at
    from source
)

select * from renamed







