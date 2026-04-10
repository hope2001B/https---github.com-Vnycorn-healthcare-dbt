

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."refund_initiated_events"
)

select * from source