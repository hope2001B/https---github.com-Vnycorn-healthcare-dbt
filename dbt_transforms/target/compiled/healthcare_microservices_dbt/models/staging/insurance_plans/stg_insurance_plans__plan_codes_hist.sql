

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."promo_codes_hist"
)

select * from source