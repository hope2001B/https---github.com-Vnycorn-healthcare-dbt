
  
  create view "food_delivery"."dev_staging"."stg_analytics__experiment_results_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."experiment_results_hist"
  );
