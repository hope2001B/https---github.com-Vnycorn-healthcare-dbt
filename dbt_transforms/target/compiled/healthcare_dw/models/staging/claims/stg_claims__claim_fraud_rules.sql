

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."fraud_rules"
)

select * from source