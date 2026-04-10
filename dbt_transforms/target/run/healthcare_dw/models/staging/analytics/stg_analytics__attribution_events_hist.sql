
  
  create view "food_delivery"."dev_staging"."stg_analytics__attribution_events_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."attribution_events_hist"
  );
