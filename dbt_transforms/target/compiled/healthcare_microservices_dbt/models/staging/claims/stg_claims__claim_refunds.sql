

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_refunds"
)

select * from source