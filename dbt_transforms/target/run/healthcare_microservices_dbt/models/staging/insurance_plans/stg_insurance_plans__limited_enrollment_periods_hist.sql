
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__limited_enrollment_periods_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."flash_sales_hist"
)

select * from source
  );
