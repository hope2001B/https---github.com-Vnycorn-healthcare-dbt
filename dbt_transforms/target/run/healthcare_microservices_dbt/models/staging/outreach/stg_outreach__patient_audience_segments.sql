
  
  create view "healthcare"."dev_staging"."stg_outreach__patient_audience_segments__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."audience_segments"
)

select * from source
  );
