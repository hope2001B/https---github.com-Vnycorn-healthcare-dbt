

with source as (
    select * from "healthcare"."RAW_PLATFORM"."cancellation_reasons"
)

select * from source