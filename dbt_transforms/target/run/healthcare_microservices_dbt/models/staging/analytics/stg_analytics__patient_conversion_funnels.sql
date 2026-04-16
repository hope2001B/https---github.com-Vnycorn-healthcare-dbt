
  
  create view "healthcare"."dev_staging"."stg_analytics__patient_conversion_funnels__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."conversion_funnels"
)

select * from source
  );
