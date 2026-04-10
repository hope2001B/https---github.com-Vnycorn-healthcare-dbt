
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointment_queue_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ORDERS"."add_to_cart_events"
  );
