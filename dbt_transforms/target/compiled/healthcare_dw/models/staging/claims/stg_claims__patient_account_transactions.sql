

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."gift_card_transactions"
)

select * from source