

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_failures"
)

select * from source