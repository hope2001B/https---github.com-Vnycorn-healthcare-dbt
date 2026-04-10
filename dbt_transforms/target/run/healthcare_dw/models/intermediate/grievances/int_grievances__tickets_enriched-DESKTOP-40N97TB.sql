
  
  create view "food_delivery"."dev_intermediate"."int_grievances__tickets_enriched__dbt_tmp" as (
    

/*
    Enriched Support Tickets

    Joins support tickets with their category, priority, status, and related
    entity information to create a comprehensive ticket record. This is the
    foundational support intermediate model for downstream analytics.

    Grain: One row per support ticket
    Primary key: ticket_id
*/

with tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_categories"
),

priorities as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_priorities"
),

statuses as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_status"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

agent_assignments as (
    select * from "food_delivery"."dev_staging"."stg_grievances__staff_assignments"
),

-- Get the latest agent assignment per ticket
latest_assignment as (
    select
        ticket_id,
        agent_id,
        created_at,
        row_number() over (partition by ticket_id order by created_at desc) as rn
    from agent_assignments
),

final as (
    select
        -- Ticket identifiers
        t.ticket_id,
        


    MD5(
        COALESCE(CAST(t.ticket_id AS VARCHAR), '_NULL_')
    )

 as ticket_key,

        -- patient context
        t.customer_id,
        c.first_name as patient_first_name,
        c.last_name as patient_last_name,
        c.email as patient_email,
        c.account_status as patient_account_status,

        -- encounter context
        t.order_id,
        o.total_amount as encounter_total_amount,
        o.status as status,
        o.restaurant_id,

        -- Ticket classification
        t.category_id,
        cat.name as category_name,
        t.priority_id,
        pri.name as priority_name,
        t.status_id,
        st.name as status_name,

        -- Ticket details
        t.subject,
        t.description,
        t.channel,
        t.related_entity_type,
        t.related_entity_id,

        -- Agent info
        la.agent_id as assigned_agent_id,
        la.created_at as last_assigned_at,

        -- Resolution timing
        t.first_response_at,
        t.resolved_at,
        t.created_at,
        t.updated_at,

        -- Derived time metrics (in minutes)
        case
            when t.first_response_at is not null
            then date_diff('minute', t.created_at, t.first_response_at)
            else null
        end as first_response_minutes,

        case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
            else null
        end as resolution_minutes,

        -- Status flags
        case when t.resolved_at is not null then true else false end as is_resolved,
        case when t.first_response_at is not null then true else false end as has_first_response,
        case when t.order_id is not null then true else false end as is_encounter_related,

        -- Date dimensions
        date(t.created_at) as ticket_date,
        extract(hour from t.created_at) as ticket_hour,
        dayofweek(t.created_at) as ticket_day_of_week

    from tickets t
    left join categories cat on t.category_id = cat.category_id
    left join priorities pri on t.priority_id = pri.priority_id
    left join statuses st on t.status_id = st.status_id
    left join encounters o on t.order_id = o.order_id
    left join patients c on t.customer_id = c.customer_id
    left join latest_assignment la on t.ticket_id = la.ticket_id and la.rn = 1
)

select * from final
  );
