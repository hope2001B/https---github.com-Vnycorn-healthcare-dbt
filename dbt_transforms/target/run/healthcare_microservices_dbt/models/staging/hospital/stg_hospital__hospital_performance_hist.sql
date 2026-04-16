
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_performance_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_performance_hist"
)

select * from source
  );
