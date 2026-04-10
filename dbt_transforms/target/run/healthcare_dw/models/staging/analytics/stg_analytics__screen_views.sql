
  
  create view "food_delivery"."dev_staging"."stg_analytics__screen_views__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."screen_views"
  );
