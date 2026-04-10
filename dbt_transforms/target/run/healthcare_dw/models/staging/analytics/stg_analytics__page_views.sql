
  
  create view "food_delivery"."dev_staging"."stg_analytics__page_views__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."page_views"
)

select * from source
  );
