
  
  create view "healthcare"."dev_staging"."stg_analytics__session_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."session_events"
  );
