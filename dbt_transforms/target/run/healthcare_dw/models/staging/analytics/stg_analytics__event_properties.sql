
  
  create view "food_delivery"."dev_staging"."stg_analytics__event_properties__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."event_properties"
  );
