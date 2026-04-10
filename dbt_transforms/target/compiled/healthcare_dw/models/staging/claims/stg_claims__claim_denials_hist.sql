

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."chargebacks_hist"
)

select * from source