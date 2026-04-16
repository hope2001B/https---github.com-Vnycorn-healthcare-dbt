

with source as (
    select * from "healthcare"."RAW_SUPPORT"."compensation_requests_hist"
)

select * from source