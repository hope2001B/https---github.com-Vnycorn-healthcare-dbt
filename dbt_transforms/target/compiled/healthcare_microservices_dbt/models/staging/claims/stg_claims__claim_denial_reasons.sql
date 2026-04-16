

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."chargeback_reasons"
)

select * from source