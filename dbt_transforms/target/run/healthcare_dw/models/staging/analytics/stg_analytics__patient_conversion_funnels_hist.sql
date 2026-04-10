
  
  create view "food_delivery"."dev_staging"."stg_analytics__patient_conversion_funnels_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."conversion_funnels_hist"
  );
