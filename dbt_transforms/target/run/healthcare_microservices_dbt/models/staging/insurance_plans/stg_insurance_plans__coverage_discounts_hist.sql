
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__coverage_discounts_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."discounts_hist"
)

select * from source
  );
