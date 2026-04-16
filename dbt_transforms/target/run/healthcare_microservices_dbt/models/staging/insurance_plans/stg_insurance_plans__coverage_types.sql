
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__coverage_types__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."discount_types"
)

select * from source
  );
