
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointment_checkin_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ORDERS"."cart_events"
  );
