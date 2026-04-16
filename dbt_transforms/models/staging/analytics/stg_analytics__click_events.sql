{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'click_events') }}
),
renamed as (
    select
        element_id,
        element_type,
        error_message,
        stack_trace,
        customer_id          as patient_id,
        timestamp,
        click_id,
        session_id,
        element_text,
        page_name,
        x_position,
        y_position
    from source
)

select * from renamed







