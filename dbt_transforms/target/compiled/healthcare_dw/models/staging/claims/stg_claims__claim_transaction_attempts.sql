

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."transaction_attempts"
)

select * from source