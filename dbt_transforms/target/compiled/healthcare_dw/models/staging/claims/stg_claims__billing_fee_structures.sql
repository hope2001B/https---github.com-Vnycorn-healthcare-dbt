

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."fee_structures"
)

select * from source