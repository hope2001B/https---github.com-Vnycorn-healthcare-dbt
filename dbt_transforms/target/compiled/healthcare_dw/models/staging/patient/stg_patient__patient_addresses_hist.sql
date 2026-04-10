

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_addresses_hist"
)

select * from source