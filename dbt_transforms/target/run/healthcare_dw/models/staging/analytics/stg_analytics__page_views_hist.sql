
  
  create view "food_delivery"."dev_staging"."stg_analytics__page_views_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."page_views_hist"
  );
