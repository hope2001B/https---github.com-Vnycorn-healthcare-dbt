
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_eligibility__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."campaign_targets"
)

select * from source
  );
