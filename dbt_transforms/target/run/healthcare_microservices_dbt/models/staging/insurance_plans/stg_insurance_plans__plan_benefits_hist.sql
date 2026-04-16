
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_benefits_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."bundle_deals_hist"
)

select * from source
  );
