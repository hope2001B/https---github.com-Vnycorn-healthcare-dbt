

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."response_sent_events"
)

select * from source