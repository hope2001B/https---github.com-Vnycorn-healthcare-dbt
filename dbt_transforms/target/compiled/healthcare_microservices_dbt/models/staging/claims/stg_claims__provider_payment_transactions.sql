

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."provider_transactions"
)

select * from source