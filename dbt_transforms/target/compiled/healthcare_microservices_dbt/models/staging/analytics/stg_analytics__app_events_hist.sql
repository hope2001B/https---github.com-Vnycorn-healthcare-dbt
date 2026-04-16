

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."app_events_hist"
)

select * from source