
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_billing_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ORDERS"."payment_attempt_events"
  );
