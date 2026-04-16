
  
  create view "healthcare"."dev_staging"."stg_analytics__view_durations__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."view_durations"
  );
