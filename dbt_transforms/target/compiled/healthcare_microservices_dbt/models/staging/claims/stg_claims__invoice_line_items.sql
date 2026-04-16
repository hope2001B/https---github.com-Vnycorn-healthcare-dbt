

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."invoice_line_items"
)

select * from source