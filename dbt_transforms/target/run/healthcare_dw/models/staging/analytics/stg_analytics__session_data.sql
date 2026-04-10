
  
  create view "food_delivery"."dev_staging"."stg_analytics__session_data__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."session_data"
)

select * from source
  );
