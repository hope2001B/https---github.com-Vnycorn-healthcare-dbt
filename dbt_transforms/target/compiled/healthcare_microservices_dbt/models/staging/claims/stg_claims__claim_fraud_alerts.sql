

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."fraud_alerts"
)

select * from source