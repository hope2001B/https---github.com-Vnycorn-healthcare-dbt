
  
  create view "food_delivery"."dev_staging"."stg_analytics__patient_journeys_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."user_journeys_hist"
  );
