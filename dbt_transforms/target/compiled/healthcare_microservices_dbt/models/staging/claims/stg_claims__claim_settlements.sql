

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_settlements"
)

select * from source