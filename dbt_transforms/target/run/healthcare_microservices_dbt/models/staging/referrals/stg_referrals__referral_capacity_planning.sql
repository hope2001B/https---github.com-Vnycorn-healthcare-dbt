
  
  create view "healthcare"."dev_staging"."stg_referrals__referral_capacity_planning__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_LOGISTICS"."capacity_planning"
)

select * from source
  );
