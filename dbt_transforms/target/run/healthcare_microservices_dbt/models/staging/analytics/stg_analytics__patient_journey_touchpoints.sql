
  
  create view "healthcare"."dev_staging"."stg_analytics__patient_journey_touchpoints__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."journey_touchpoints"
  );
