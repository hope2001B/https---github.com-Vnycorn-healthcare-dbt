

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."agent_assignments_hist"
)

select * from source