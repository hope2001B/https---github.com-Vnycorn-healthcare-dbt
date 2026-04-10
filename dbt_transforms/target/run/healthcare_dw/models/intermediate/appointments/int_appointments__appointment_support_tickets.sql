
  
  create view "food_delivery"."dev_intermediate"."int_appointments__appointment_support_tickets__dbt_tmp" as (
    

/*
    encounters with Support Tickets

    Joins encounters with their associated support tickets to analyze
    encounter-related support issues, resolution times, and ticket categories.

    Grain: One row per support ticket
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

support_tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

ticket_categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_categories"
),

escalations as (
    select * from "food_delivery"."dev_staging"."stg_grievances__escalations"
),

resolutions as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolutions"
),

-- Check for escalations per ticket
ticket_escalations as (
    select
        ticket_id,
        count(*) as escalation_count,
        count(distinct escalation_id) as max_escalation_level
    from escalations
    group by ticket_id
),

-- Get resolution details per ticket
ticket_resolutions as (
    select
        ticket_id,
        resolution_type_id as resolution_type,
        notes as resolution_notes,
        created_at as resolved_at,
        row_number() over (
            partition by ticket_id
            order by created_at desc
        ) as rn
    from resolutions
),

final as (
    select
        -- Ticket identifiers
        st.ticket_id,
        st.ticket_id as ticket_uuid,
        st.ticket_id,
        st.customer_id,

        -- encounter context
        o.restaurant_id,
        o.status as encounter_status,
        o.total_amount as encounter_total_amount,
        o.adjustment_amount as encounter_subtotal,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        -- Ticket details
        st.subject as ticket_subject,
        st.status_id as ticket_status,
        st.priority_id as ticket_priority,
        st.channel as ticket_channel,
        st.category_id,
        tc.name as ticket_category_name,

        -- Resolution details
        tr.resolution_type,
        tr.resolution_notes,
        tr.resolved_at,

        -- Escalation details
        coalesce(te.escalation_count, 0) as escalation_count,
        te.max_escalation_level,
        case when te.escalation_count > 0 then true else false end as was_escalated,

        -- Resolution time analysis
        datediff('minute', st.created_at, tr.resolved_at) as resolution_time_minutes,
        datediff('hour', st.created_at, tr.resolved_at) as resolution_time_hours,
        case
            when tr.resolved_at is null then 'unresolved'
            when datediff('hour', st.created_at, tr.resolved_at) <= 1 then 'within_1_hour'
            when datediff('hour', st.created_at, tr.resolved_at) <= 4 then 'within_4_hours'
            when datediff('hour', st.created_at, tr.resolved_at) <= 24 then 'within_24_hours'
            else 'over_24_hours'
        end as resolution_speed_category,

        -- Time between encounter and ticket creation
        datediff('minute', o.appointment_at, st.created_at) as minutes_after_encounter_to_ticket,

        -- Timestamps
        st.created_at as ticket_created_at,
        o.appointment_at as encounter_created_at,
        date(o.appointment_at) as encounter_date

    from support_tickets st
    left join encounters o on st.ticket_id = o.appointment_id
    left join ticket_categories tc on st.category_id = tc.category_id
    left join ticket_escalations te on st.ticket_id = te.ticket_id
    left join ticket_resolutions tr on st.ticket_id = tr.ticket_id and tr.rn = 1
)

select * from final
  );
