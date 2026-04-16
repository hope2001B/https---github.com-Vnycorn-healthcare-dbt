

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_methods"
)

select * from source