
  
  create view "food_delivery"."dev_staging"."stg_analytics__attribution_models__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."attribution_models"
  );
