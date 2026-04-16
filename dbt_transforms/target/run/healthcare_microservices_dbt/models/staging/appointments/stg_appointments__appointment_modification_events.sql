
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_modification_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ORDERS"."order_modification_events"
  );
