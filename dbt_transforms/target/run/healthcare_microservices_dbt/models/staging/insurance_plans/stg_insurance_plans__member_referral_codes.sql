
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__member_referral_codes__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."referral_codes"
)

select * from source
  );
