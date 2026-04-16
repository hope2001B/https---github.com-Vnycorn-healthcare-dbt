
  
  create view "healthcare"."dev_staging"."stg_outreach__patient_conversion_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."conversion_events"
)

select * from source
  );
