
  
  create view "healthcare"."dev_staging"."stg_appointments__appointment_status_events__dbt_tmp" as (
    

with source as (
  select * from "healthcare"."RAW_ORDERS"."status_update_events"
),
renamed as (
  select
    event_id,
    order_id as appointment_id,
    old_status,
    new_status,
    event_timestamp
  from source
)
select * from renamed
  );
