
  
  create view "healthcare"."dev_staging"."stg_analytics__attribution_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."attribution_events"
)

select * from source
  );
