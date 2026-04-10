
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__premium_rates_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."surge_pricing_hist"
)

select * from source
  );
