

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payments_hist"
)

select * from source