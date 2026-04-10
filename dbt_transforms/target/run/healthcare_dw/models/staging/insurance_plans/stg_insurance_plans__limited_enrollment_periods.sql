
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__limited_enrollment_periods__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."flash_sales"
)

select * from source
  );
