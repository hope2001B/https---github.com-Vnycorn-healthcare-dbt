

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."transaction_attempts"
)

select * from source