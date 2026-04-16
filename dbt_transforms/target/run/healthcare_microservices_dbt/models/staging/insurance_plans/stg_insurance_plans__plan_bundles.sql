
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_bundles__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."combo_offers"
)

select * from source
  );
