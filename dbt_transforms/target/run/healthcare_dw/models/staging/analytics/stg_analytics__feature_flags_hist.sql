
  
  create view "food_delivery"."dev_staging"."stg_analytics__feature_flags_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."feature_flags_hist"
  );
