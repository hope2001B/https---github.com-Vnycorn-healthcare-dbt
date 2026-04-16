{{
    config(
        materialized='view',
        tags=['healthcare_analytics', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'app_events_hist') }}
),
renamed as (
    select
        event_id,
        event_type_id,
        customer_id          as patient_id,
        event_data,
        event_timestamp,
        hist_id,
        valid_from,
        valid_to,
        operation
    from source
)

select * from renamed







