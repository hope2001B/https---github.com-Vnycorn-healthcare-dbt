
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_checkin_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ORDERS"."cart_events"
  );
