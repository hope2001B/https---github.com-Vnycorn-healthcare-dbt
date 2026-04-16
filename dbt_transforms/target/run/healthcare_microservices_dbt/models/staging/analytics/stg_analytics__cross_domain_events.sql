
  
  create view "healthcare"."dev_staging"."stg_analytics__cross_domain_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."cross_domain_events"
  );
