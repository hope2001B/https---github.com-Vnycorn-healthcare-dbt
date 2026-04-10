
  
  create view "food_delivery"."dev_staging"."stg_referrals__referral_capacity_planning__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_LOGISTICS"."capacity_planning"
)

select * from source
  );
