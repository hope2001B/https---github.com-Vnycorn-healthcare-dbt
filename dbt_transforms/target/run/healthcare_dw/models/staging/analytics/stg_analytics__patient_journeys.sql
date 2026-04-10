
  
  create view "food_delivery"."dev_staging"."stg_analytics__patient_journeys__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."user_journeys"
)

select * from source
  );
