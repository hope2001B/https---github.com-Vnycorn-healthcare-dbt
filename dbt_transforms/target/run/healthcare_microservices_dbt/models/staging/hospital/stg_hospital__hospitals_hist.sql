
  
  create view "healthcare"."dev_staging"."stg_hospital__hospitals_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurants_hist"
)

select * from source
  );
