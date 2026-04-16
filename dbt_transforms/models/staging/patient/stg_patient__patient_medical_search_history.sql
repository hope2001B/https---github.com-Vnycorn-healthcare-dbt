{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_search_history') }}
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        search_query,
        results_count,
        clicked_result_id,
        event_timestamp,
        search_id,
        search_type,
        filters_json,
        clicked_result_type,
        resulted_in_order,
        order_id             as appointment_id,
        created_at
    from source
)

select * from renamed






