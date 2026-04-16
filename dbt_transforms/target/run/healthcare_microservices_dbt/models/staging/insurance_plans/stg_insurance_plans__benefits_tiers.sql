
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__benefits_tiers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."reward_tiers"
)

select * from source
  );
