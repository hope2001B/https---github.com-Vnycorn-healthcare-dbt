

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."free_delivery_thresholds"
)

select * from source