
  
  create view "food_delivery"."dev_staging"."stg_analytics__patient_journey_touchpoints__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."journey_touchpoints"
  );
