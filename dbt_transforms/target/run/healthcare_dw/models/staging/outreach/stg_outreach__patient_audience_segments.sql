
  
  create view "food_delivery"."dev_staging"."stg_outreach__patient_audience_segments__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."audience_segments"
)

select * from source
  );
