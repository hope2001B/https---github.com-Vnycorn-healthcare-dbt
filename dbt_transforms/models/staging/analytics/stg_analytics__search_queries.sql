{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'search_queries') }}
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        search_type,
        results_count,
        timestamp,
        query_id,
        query_text,
        clicked_result_position
    from source
)

select * from renamed







