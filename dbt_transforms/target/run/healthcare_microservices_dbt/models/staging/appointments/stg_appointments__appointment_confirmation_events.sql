
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_confirmation_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ORDERS"."checkout_started_events"
  );
