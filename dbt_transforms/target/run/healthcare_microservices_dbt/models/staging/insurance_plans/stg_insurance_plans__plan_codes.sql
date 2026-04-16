
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_codes__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."promo_codes"
)

select * from source
  );
