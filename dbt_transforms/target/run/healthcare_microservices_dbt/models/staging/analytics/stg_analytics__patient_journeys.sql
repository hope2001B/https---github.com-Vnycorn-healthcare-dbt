
  
  create view "healthcare"."dev_staging"."stg_analytics__patient_journeys__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."user_journeys"
)

select * from source
  );
