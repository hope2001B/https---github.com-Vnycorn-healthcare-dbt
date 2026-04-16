{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'compensation_requests') }}
),
renamed as (
    select
        request_id,
        ticket_id,
        customer_id          as patient_id,
        comp_type_id,
        requested_amount,
        approved_amount,
        status,
        reason,
        created_at,
        processed_at
    from source
)

select * from renamed





