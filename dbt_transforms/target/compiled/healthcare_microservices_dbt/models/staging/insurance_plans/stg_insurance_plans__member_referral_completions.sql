

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."referral_completions"
)

select * from source