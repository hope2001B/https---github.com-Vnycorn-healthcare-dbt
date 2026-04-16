
  
  create view "healthcare"."dev_staging"."stg_analytics__app_events_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."app_events_hist"
)

select * from source
  );
