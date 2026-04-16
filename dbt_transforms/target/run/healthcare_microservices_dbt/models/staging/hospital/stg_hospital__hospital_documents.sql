
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_documents__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_documents"
)

select * from source
  );
