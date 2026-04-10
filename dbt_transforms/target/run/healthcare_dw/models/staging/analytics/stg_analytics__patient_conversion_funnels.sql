
  
  create view "food_delivery"."dev_staging"."stg_analytics__patient_conversion_funnels__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."conversion_funnels"
)

select * from source
  );
