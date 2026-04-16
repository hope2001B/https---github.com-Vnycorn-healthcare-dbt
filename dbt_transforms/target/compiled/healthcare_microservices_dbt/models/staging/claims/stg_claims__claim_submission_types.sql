

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_method_types"
)

select * from source