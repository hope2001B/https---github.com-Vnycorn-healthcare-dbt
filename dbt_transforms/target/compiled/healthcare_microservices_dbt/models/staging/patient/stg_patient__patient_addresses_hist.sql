

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_addresses_hist"
)

select * from source