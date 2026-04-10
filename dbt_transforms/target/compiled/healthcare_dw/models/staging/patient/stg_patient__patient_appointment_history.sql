

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_cart_history"
)

select * from source