

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."real_time_metrics"
)

select * from source