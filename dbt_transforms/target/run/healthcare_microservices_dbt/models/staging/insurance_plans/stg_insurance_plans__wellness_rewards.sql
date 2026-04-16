
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__wellness_rewards__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."loyalty_rewards"
)

select * from source
  );
