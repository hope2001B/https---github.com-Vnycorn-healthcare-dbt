
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointments__dbt_tmp" as (
    
with source as (select * from "food_delivery"."RAW_ORDERS"."order_events"),
renamed as (
    select
        order_id               as appointment_id,
        order_id,
        null::varchar          as customer_id,
        null::varchar          as patient_id,
        null::varchar          as driver_id,
        null::varchar          as restaurant_id,
        event_type             as appointment_type,
        event_type             as encounter_type,
        event_data             as appointment_details,
        event_timestamp        as appointment_at,
        event_timestamp        as created_at,
        event_timestamp        as updated_at,
        ingested_at,
        null::varchar          as status,
        null::varchar          as appointment_status,
        null::numeric          as total_amount,
        null::numeric          as adjustment_amount,
        null::numeric          as discount_amount,
        null::varchar          as insurance_plan_code,
        null::integer          as actual_duration_minutes,
        null::integer          as estimated_duration_minutes,
        null::numeric          as distance_miles,
        null::varchar          as cancelled_by,
        null::timestamp        as cancelled_at,
        null::varchar          as channel,
        null::varchar          as platform,
        null::integer          as encounter_number,
        null::boolean          as no_show_flag,
        null::boolean          as is_scheduled,
        null::timestamp        as scheduled_for
    from source)
select * from renamed
  );
