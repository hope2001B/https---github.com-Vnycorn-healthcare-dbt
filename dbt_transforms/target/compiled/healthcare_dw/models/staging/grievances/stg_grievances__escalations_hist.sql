

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."escalations_hist"
)

select * from source