
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_code_usage__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."promo_code_usage"
)

select * from source
  );
