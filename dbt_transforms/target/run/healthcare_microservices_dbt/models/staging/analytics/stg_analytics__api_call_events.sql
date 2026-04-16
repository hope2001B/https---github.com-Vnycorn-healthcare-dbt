
  
  create view "healthcare"."dev_staging"."stg_analytics__api_call_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."api_call_events"
  );
