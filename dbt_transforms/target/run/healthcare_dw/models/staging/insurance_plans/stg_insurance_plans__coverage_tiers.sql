
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__coverage_tiers__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."discount_tiers"
)

select * from source
  );
