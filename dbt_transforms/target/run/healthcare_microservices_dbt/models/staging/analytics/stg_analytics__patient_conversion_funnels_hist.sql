
  
  create view "healthcare"."dev_staging"."stg_analytics__patient_conversion_funnels_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."conversion_funnels_hist"
  );
