
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_promotions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."campaigns"
)

select * from source
  );
