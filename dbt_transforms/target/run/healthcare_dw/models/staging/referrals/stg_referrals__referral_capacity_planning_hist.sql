
  
  create view "food_delivery"."dev_staging"."stg_referrals__referral_capacity_planning_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_LOGISTICS"."capacity_planning_hist"
  );
