

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."provider_transactions"
)

select * from source