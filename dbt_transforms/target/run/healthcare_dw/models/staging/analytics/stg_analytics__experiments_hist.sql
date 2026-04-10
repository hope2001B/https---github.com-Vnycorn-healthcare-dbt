
  
  create view "food_delivery"."dev_staging"."stg_analytics__experiments_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."experiments_hist"
)

select * from source
  );
