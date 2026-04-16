

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."settlement_batches"
)

select * from source