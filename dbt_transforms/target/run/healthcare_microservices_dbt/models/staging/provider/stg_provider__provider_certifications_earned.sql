
  
  create view "healthcare"."dev_staging"."stg_provider__provider_certifications_earned__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_achievements"
)

select * from source
  );
