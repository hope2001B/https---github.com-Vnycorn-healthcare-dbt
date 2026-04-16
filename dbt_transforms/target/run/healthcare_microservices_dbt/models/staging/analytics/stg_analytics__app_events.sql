
  
  create view "healthcare"."dev_staging"."stg_analytics__app_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."app_events"
)

select * from source
  );
