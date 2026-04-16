
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_administration__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_owners"
)

select * from source
  );
