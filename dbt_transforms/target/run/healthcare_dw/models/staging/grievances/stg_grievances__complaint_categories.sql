
  
  create view "food_delivery"."dev_staging"."stg_grievances__complaint_categories__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."complaint_categories"
)

select * from source
  );
