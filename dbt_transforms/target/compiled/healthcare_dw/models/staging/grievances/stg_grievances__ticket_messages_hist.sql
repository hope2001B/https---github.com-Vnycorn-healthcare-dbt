

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."ticket_messages_hist"
)

select * from source