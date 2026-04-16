

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."wallet_balances"
)

select * from source