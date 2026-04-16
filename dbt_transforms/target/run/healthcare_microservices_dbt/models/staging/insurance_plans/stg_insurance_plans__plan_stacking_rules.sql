
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_stacking_rules__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."promo_stacking_rules"
)

select * from source
  );
