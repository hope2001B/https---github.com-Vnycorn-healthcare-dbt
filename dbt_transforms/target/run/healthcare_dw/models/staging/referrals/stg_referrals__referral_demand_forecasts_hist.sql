
  
  create view "food_delivery"."dev_staging"."stg_referrals__referral_demand_forecasts_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_LOGISTICS"."demand_forecasts_hist"
  );
