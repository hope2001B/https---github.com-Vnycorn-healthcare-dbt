

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."refund_initiated_events"
)

select * from source