
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__premium_rate_history__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."surge_history"
)

select * from source
  );
