
  
  create view "healthcare"."dev_staging"."stg_grievances__grievance_tickets__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."support_tickets"
),
renamed as (
    select
        event_id,
        related_entity_type,
        ticket_id,
        event_data,
        event_timestamp,
        created_at,
        customer_id          as patient_id,
        order_id             as appointment_id,
        category_id,
        priority_id,
        status_id,
        subject,
        description,
        channel,
        updated_at,
        resolved_at,
        first_response_at,
        related_entity_id
    from source
)

select * from renamed
  );
