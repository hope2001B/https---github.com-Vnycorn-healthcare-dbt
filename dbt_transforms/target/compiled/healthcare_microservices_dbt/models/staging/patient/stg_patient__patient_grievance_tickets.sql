

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_support_tickets"
)

select * from source