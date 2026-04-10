
  
  create view "food_delivery"."dev_staging"."stg_analytics__cross_domain_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."cross_domain_events"
  );
