

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."refund_reasons"
)

select * from source