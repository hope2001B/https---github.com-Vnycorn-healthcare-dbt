

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."refunds_hist"
)

select * from source