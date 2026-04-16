
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__deductible_thresholds__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."free_delivery_thresholds"
)

select * from source
  );
