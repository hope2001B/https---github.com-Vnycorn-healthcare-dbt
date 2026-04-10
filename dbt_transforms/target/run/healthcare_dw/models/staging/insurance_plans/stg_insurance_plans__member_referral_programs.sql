
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__member_referral_programs__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."referral_programs"
)

select * from source
  );
