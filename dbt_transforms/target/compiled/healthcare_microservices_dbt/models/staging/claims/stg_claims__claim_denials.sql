

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."chargebacks"
)

select * from source