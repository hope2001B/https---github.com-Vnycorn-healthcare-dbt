

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."invoices"
)

select * from source