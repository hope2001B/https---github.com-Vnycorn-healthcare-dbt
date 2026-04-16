

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_providers"
)

select * from source