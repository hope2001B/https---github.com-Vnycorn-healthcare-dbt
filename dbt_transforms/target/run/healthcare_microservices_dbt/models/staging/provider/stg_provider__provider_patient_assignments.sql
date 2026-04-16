
  
  create view "healthcare"."dev_staging"."stg_provider__provider_patient_assignments__dbt_tmp" as (
    

with source as (
  select * from "healthcare"."RAW_DRIVER"."driver_assignments"
),
renamed as (
  select
    event_id,
    driver_id as provider_id,
    order_id as appointment_id,
    response_time_seconds,
    accepted,
    decline_reason,
    event_timestamp
  from source
)
select * from renamed
  );
