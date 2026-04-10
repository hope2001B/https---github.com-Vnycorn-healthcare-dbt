
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointment_status_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ORDERS"."status_update_events"
  );
