

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payout_events"
)

select * from source