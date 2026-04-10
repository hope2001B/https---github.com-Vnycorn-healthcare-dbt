

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payment_limits"
)

select * from source