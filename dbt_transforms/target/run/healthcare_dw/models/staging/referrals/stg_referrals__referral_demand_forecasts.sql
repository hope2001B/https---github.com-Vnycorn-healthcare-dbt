
  
  create view "food_delivery"."dev_staging"."stg_referrals__referral_demand_forecasts__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_LOGISTICS"."demand_forecasts"
)

select * from source
  );
