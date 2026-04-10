
  
  create view "food_delivery"."dev_staging"."stg_analytics__search_queries__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."search_queries"
)

select * from source
  );
