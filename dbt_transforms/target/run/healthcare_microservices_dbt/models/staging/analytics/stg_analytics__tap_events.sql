
  
  create view "healthcare"."dev_staging"."stg_analytics__tap_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."tap_events"
  );
