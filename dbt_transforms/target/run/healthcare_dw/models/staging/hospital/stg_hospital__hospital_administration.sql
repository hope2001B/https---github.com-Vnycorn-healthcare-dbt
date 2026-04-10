
  
  create view "food_delivery"."dev_staging"."stg_hospital__hospital_administration__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_RESTAURANT"."restaurant_owners"
)

select * from source
  );
