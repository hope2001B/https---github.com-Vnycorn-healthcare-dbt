
  
  create view "food_delivery"."dev_staging"."stg_grievances__resolution_outcomes__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."resolution_outcomes"
)

select * from source
  );
