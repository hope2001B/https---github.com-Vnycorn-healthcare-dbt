
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_health_scores__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_health_scores"
)

select * from source
  );
