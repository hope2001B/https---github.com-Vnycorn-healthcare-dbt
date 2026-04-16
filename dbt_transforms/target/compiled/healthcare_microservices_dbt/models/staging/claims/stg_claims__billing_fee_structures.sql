

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."fee_structures"
)

select * from source