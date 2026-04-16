

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_notifications"
)

select * from source