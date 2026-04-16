
  
  create view "healthcare"."dev_staging"."stg_patient__patient_appointment_history__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_cart_history"
),
renamed as (
    select
        restaurant_id        as facility_id,
        customer_id          as patient_id,
        cart_id,
        item_count,
        abandoned_reason,
        event_timestamp,
        session_id,
        items_json,
        subtotal,
        status,
        converted_order_id,
        created_at,
        updated_at,
        expired_at
    from source
)

select * from renamed
  );
