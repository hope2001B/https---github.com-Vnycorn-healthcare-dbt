
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__premium_rate_history__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."surge_history"
)

select * from source
  );
