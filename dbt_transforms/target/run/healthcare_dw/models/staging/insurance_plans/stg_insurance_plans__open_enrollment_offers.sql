
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__open_enrollment_offers__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."limited_time_offers"
)

select * from source
  );
