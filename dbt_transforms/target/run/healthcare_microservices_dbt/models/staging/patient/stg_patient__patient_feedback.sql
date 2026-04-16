
  
  create view "healthcare"."dev_staging"."stg_patient__patient_feedback__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_feedback"
),
renamed as (
    select
        feedback_id,
        customer_id          as patient_id,
        session_id,
        feedback_type,
        device_type,
        app_version,
        event_timestamp,
        order_id             as appointment_id,
        category,
        rating,
        comment,
        sentiment_score,
        is_resolved,
        resolved_at,
        resolved_by,
        resolution_notes,
        created_at
    from source
)

select * from renamed
  );
