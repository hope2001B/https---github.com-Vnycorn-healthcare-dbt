
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__open_enrollment_offers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."limited_time_offers"
)

select * from source
  );
