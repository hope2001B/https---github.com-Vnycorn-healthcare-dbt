
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointment_events_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ORDERS"."order_events_hist"
  );
