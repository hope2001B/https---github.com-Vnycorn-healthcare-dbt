

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."refunds_hist"
)

select * from source