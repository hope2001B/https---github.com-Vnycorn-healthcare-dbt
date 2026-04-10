
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointment_modification_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ORDERS"."order_modification_events"
  );
