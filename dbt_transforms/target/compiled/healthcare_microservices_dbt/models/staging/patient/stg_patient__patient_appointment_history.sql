

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_cart_history"
)

select * from source