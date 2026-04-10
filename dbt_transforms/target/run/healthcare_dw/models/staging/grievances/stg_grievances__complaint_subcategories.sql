
  
  create view "food_delivery"."dev_staging"."stg_grievances__complaint_subcategories__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."complaint_subcategories"
)

select * from source
  );
