

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_disputes"
)

select * from source