
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_ratings__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_ratings"
)

select * from source
  );
