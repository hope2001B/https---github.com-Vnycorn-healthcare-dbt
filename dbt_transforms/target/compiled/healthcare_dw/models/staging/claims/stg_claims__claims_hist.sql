

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payments_hist"
)

select * from source