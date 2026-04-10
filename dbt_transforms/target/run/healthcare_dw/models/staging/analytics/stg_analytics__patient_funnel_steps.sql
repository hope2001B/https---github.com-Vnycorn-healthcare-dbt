
  
  create view "food_delivery"."dev_staging"."stg_analytics__patient_funnel_steps__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."funnel_steps"
)

select * from source
  );
