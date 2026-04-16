

with source as (
    select * from "healthcare"."RAW_SUPPORT"."support_tickets_hist"
)

select * from source