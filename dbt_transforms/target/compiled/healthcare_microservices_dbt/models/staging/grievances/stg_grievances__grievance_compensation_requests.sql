

with source as (
    select * from "healthcare"."RAW_SUPPORT"."compensation_requests"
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