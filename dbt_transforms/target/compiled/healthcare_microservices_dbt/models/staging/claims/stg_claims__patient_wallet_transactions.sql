

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."wallet_transactions"
)

select * from source