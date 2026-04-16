

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_search_history"
)

select * from source