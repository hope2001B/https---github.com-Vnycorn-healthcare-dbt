
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_reviews__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_reviews"
)

select * from source
  );
