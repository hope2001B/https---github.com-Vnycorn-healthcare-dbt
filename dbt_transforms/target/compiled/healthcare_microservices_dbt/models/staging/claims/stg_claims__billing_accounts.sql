

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."billing_accounts"
)

select * from source