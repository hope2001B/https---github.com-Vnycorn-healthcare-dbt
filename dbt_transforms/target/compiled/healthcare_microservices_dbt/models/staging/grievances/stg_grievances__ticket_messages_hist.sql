

with source as (
    select * from "healthcare"."RAW_SUPPORT"."ticket_messages_hist"
)

select * from source