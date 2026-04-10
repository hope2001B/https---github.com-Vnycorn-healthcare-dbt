

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."promo_stacking_rules"
)

select * from source