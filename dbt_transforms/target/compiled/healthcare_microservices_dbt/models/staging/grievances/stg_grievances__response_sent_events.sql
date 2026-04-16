

with source as (
    select * from "healthcare"."RAW_SUPPORT"."response_sent_events"
)

select * from source