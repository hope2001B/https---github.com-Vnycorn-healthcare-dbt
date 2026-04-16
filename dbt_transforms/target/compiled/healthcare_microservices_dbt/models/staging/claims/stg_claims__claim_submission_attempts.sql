

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_attempts"
)

select * from source