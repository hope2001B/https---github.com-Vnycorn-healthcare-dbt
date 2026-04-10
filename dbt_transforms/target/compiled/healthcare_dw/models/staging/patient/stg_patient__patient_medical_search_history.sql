

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_search_history"
)

select * from source