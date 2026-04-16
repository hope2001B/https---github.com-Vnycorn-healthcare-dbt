
  
  create view "healthcare"."dev_staging"."stg_outreach__patient_audience_segments_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."audience_segments_hist"
)

select * from source
  );
