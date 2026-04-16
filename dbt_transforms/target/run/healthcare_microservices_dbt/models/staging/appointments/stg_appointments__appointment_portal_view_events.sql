
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_portal_view_events__dbt_tmp" as (
    

select * from "healthcare"."RAW_ORDERS"."order_view_events"
  );
