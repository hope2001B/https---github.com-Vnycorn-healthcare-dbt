

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."order_payment_splits"
)

select * from source