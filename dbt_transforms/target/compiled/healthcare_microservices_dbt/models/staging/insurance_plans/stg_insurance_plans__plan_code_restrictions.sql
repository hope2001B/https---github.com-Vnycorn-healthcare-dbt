

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."promo_code_restrictions"
)

select * from source