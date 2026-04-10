

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."compensation_requests_hist"
)

select * from source