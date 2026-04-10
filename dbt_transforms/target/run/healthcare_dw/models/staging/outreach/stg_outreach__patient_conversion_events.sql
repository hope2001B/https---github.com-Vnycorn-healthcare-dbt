
  
  create view "food_delivery"."dev_staging"."stg_outreach__patient_conversion_events__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."conversion_events"
)

select * from source
  );
