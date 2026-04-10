

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payout_events"
)

select * from source