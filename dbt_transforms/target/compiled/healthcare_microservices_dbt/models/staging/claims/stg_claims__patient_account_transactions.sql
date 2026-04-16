

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."gift_card_transactions"
)

select * from source