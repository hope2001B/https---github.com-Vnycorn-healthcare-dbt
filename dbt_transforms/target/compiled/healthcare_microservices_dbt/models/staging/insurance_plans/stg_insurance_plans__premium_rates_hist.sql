

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."surge_pricing_hist"
)

select * from source