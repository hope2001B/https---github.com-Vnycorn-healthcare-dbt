

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."surge_history"
)

select * from source