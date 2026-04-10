
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__deductible_thresholds__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."free_delivery_thresholds"
)

select * from source
  );
