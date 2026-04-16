
  
  create view "healthcare"."dev_staging"."stg_analytics__event_properties__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."event_properties"
  );
