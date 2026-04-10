

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payment_method_types"
)

select * from source