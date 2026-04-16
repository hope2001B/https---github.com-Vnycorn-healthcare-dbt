

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."limit_overrides"
)

select * from source