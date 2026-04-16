

with source as (
    select * from "healthcare"."RAW_SUPPORT"."agent_assignments_hist"
)

select * from source