
  
  create view "healthcare"."dev_staging"."stg_referrals__referral_demand_forecasts_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_LOGISTICS"."demand_forecasts_hist"
  );
