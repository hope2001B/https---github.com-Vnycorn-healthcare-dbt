
  
  create view "food_delivery"."dev_staging"."stg_grievances__resolutions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."resolutions"
)

select * from source
  );
