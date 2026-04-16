
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__coverage_rate_zones__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."surge_zones"
)

select * from source
  );
