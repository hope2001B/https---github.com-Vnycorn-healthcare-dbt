

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."invoices"
)

select * from source