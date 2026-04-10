

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."cancellation_reasons"
)

select * from source