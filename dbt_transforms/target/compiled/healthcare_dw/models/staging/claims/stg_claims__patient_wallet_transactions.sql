

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."wallet_transactions"
)

select * from source