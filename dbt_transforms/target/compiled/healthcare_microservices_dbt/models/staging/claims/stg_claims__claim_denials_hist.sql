

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."chargebacks_hist"
)

select * from source