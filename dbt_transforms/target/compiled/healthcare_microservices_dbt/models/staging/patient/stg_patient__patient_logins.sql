

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_sessions"
)

select * from source