
  
  create view "healthcare"."dev_staging"."stg_patient__patient_grievance_tickets__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_support_tickets"
),
renamed as (
    select
        ticket_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        ticket_number,
        category,
        subcategory,
        subject,
        description,
        priority,
        status,
        channel,
        assigned_agent_id,
        first_response_at,
        resolution_time_hours,
        satisfaction_rating,
        tags,
        created_at,
        updated_at,
        resolved_at,
        closed_at
    from source
)

select * from renamed
  );
