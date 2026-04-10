
  
  create view "food_delivery"."dev_staging"."stg_grievances__grievances__dbt_tmp" as (
    
with source as (
    select * from "food_delivery"."RAW_SUPPORT"."support_tickets"
),
renamed as (
    select
        event_id            as ticket_id,
        customer_id,
        null::varchar       as restaurant_id,
        order_id,
        null::varchar       as grievance_type,
        null::varchar       as grievance_category,
        null::varchar       as subject,
        null::varchar       as description,
        null::varchar       as severity,
        status_id::varchar  as status,
        null::varchar       as assigned_to,
        null::varchar       as resolution_notes,
        null::timestamp     as resolved_at,
        null::integer       as days_to_resolution,
        null::integer       as satisfaction_score,
        null::timestamp     as submitted_at,
        null::timestamp     as created_at,
        null::timestamp     as updated_at
    from source
)
select * from renamed
  );
