

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_adjustments"
)

select * from source