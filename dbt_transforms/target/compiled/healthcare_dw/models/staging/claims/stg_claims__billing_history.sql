

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."billing_history"
)

select * from source