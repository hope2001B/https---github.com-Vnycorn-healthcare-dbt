

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."settlement_batches"
)

select * from source