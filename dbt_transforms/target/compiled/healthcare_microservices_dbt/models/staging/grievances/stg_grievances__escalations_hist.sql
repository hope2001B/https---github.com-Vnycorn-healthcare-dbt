

with source as (
    select * from "healthcare"."RAW_SUPPORT"."escalations_hist"
)

select * from source