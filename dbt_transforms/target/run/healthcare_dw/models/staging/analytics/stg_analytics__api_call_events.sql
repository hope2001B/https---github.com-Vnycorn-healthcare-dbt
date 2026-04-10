
  
  create view "food_delivery"."dev_staging"."stg_analytics__api_call_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."api_call_events"
  );
