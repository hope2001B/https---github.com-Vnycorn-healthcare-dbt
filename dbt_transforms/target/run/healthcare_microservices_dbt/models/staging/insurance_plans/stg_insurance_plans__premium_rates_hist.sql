
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__premium_rates_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."surge_pricing_hist"
)

select * from source
  );
