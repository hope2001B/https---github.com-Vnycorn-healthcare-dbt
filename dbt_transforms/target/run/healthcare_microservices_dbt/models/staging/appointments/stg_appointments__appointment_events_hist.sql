
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_events_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ORDERS"."order_events_hist"
  );
