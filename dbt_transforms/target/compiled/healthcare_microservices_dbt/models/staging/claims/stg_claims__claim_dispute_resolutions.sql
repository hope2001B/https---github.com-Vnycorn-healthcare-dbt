

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."dispute_resolutions"
)

select * from source