

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."chargeback_reasons"
)

select * from source