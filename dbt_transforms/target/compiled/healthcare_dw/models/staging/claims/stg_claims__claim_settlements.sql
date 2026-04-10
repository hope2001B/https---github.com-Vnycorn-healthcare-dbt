

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payment_settlements"
)

select * from source