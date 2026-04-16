
  
  create view "healthcare"."dev_staging"."stg_provider__provider_support_tickets__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_support_tickets"
),
renamed as (
    select
        ticket_id,
        driver_id            as provider_id,
        order_id             as appointment_id,
        ticket_type,
        category,
        subcategory,
        priority,
        subject,
        description,
        status,
        assigned_to,
        resolution,
        satisfaction_rating,
        created_at,
        updated_at,
        resolved_at
    from source
)

select * from renamed
  );
