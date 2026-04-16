
  
  create view "healthcare"."dev_staging"."stg_analytics__patient_journeys_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."user_journeys_hist"
  );
