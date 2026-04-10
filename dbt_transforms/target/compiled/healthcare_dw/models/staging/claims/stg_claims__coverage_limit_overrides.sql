

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."limit_overrides"
)

select * from source