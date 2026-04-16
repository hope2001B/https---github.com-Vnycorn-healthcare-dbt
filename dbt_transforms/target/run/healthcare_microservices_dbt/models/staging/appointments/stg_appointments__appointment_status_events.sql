
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_status_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ORDERS"."status_update_events"
  );
