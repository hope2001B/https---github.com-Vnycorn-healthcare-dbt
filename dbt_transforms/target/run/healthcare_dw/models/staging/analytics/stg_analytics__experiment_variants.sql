
  
  create view "food_delivery"."dev_staging"."stg_analytics__experiment_variants__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."experiment_variants"
)

select * from source
  );
