
  
  create view "food_delivery"."dev_staging"."stg_outreach__patient_audience_segments_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."audience_segments_hist"
)

select * from source
  );
