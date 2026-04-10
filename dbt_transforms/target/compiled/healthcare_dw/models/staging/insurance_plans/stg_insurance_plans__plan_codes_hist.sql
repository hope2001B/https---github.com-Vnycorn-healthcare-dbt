

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."promo_codes_hist"
)

select * from source