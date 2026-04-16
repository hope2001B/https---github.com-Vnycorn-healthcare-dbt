

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."filter_usage"
)

select * from source