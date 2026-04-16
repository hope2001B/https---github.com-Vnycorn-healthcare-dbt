
  
  create view "healthcare"."dev_staging"."stg_analytics__patient_funnel_completions__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."funnel_completions"
  );
