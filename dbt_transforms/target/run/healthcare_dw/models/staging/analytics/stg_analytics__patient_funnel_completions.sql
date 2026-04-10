
  
  create view "food_delivery"."dev_staging"."stg_analytics__patient_funnel_completions__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."funnel_completions"
  );
