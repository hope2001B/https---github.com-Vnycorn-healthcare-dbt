
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__benefits_catalog_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."reward_catalog_hist"
)

select * from source
  );
