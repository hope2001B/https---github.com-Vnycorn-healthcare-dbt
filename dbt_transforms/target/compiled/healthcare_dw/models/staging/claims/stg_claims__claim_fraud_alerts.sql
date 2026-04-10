

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."fraud_alerts"
)

select * from source