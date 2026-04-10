

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."app_events_hist"
)

select * from source