

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."order_payment_splits"
)

select * from source