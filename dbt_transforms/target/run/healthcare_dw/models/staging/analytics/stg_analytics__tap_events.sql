
  
  create view "food_delivery"."dev_staging"."stg_analytics__tap_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."tap_events"
  );
