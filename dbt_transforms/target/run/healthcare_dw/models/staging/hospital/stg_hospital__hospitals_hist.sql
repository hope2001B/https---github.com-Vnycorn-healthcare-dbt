
  
  create view "food_delivery"."dev_staging"."stg_hospital__hospitals_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_RESTAURANT"."restaurants_hist"
)

select * from source
  );
