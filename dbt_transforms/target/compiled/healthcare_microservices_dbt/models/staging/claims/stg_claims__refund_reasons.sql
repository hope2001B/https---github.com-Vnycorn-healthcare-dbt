

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."refund_reasons"
)

select * from source