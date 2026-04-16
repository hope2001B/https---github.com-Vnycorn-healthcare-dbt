

with source as (
    select * from "healthcare"."RAW_PLATFORM"."real_time_metrics"
)

select * from source