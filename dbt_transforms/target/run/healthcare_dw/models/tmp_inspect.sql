
  
  create view "food_delivery"."dev"."tmp_inspect__dbt_tmp" as (
    select * from RAW_ANALYTICS.app_events limit 1
  );
