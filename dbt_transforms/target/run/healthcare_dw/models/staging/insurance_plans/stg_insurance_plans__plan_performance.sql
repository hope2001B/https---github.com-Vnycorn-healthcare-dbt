
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__plan_performance__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."campaign_performance"
)

select * from source
  );
