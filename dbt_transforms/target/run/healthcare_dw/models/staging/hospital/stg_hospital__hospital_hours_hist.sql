
  
  create view "food_delivery"."dev_staging"."stg_hospital__hospital_hours_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_RESTAURANT"."restaurant_hours_hist"
)

select * from source
  );
