

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_limits"
)

select * from source