
  
  create view "healthcare"."dev_staging"."stg_referrals__referral_capacity_planning_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_LOGISTICS"."capacity_planning_hist"
  );
