
  
  create view "healthcare"."dev_staging"."stg_analytics__experiment_results_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."experiment_results_hist"
  );
