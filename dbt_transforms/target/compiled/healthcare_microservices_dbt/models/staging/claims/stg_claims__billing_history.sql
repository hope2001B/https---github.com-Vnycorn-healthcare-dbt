

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."billing_history"
)

select * from source