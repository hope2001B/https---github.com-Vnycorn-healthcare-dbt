
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointment_billing_events__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ORDERS"."payment_attempt_events"
  );
