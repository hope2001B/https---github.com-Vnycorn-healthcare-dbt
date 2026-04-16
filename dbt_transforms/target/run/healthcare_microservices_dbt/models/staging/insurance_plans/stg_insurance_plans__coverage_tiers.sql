
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__coverage_tiers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."discount_tiers"
)

select * from source
  );
