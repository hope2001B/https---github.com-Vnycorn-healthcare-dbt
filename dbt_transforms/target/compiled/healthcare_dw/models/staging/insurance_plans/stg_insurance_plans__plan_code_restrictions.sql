

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."promo_code_restrictions"
)

select * from source