
  
  create view "healthcare"."dev_staging"."stg_provider__provider_reviews__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_reviews"
)

select * from source
  );
