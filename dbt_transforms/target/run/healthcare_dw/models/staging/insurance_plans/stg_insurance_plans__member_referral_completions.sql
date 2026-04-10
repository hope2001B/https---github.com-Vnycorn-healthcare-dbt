
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__member_referral_completions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."referral_completions"
)

select * from source
  );
