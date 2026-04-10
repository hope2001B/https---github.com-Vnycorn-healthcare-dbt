
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__coverage_discounts_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."discounts_hist"
)

select * from source
  );
