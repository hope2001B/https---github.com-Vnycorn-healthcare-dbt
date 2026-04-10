

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."invoice_line_items"
)

select * from source