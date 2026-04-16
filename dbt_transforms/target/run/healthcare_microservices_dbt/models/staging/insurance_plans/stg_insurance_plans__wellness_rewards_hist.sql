
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__wellness_rewards_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."loyalty_rewards_hist"
)

select * from source
  );
