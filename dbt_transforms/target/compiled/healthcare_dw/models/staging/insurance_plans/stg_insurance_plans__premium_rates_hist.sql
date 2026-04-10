

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."surge_pricing_hist"
)

select * from source