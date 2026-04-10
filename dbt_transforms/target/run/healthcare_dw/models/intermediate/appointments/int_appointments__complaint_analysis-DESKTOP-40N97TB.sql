
  
  create view "food_delivery"."dev_intermediate"."int_appointments__complaint_analysis__dbt_tmp" as (
    

/*
    encounter Complaint Analysis

    Associates patient complaints with their originating encounters and
    enriches with complaint categories and encounter context for root cause
    analysis and service improvement.

    Grain: One row per complaint
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patient_complaints as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_complaints"
),

complaint_categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__complaint_categories"
),

support_tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

facilities as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

final as (
    select
        -- Complaint identifiers
        cc.complaint_id,
        cc.customer_id,
        cc.order_id,
        


    MD5(
        COALESCE(CAST(cc.complaint_id AS VARCHAR), '_NULL_')
    )

 as complaint_key,

        -- Complaint details
        cc.complaint_type,
        cc.subject as complaint_subject,
        cc.description as complaint_text,
        cc.status as complaint_status,
        cc.severity as complaint_severity,
        cc.created_at as complaint_created_at,
        cc.resolved_at as complaint_resolved_at,

        -- Complaint category
        cc.complaint_type as complaint_category,
        cat.name as complaint_category_name,

        -- Resolution timing
        datediff('minute', cc.created_at, cc.resolved_at) as resolution_time_minutes,
        case
            when cc.resolved_at is null then 'unresolved'
            when datediff('minute', cc.created_at, cc.resolved_at) <= 30 then 'quick_resolution'
            when datediff('minute', cc.created_at, cc.resolved_at) <= 120 then 'standard_resolution'
            when datediff('minute', cc.created_at, cc.resolved_at) <= 480 then 'slow_resolution'
            else 'very_slow_resolution'
        end as resolution_speed_category,

        -- Associated support ticket
        st.ticket_id,
        st.status_id as ticket_status,
        st.priority_id as ticket_priority,

        -- patient context
        cust.first_name || ' ' || cust.last_name as patient_display_name,
        cust.account_status as patient_account_status,

        -- encounter context
        o.restaurant_id,
        r.restaurant_name,
        o.appointment_type,
        o.status as status,
        o.total_amount as encounter_total,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        -- Time from encounter to complaint
        datediff('minute', o.created_at, cc.created_at) as minutes_from_encounter_to_complaint,
        case
            when datediff('minute', o.created_at, cc.created_at) <= 60 then 'during_encounter'
            when datediff('minute', o.created_at, cc.created_at) <= 240 then 'post_encounter'
            when datediff('minute', o.created_at, cc.created_at) <= 1440 then 'next_day'
            else 'delayed_complaint'
        end as complaint_timing_category,

        -- Timestamps
        o.created_at as appointment_at,
        date(o.created_at) as encounter_date

    from patient_complaints cc
    left join encounters o on cc.order_id = o.order_id
    left join complaint_categories cat on cc.complaint_type = cat.name
    left join support_tickets st on cc.order_id = st.order_id and cc.customer_id = st.customer_id
    left join patients cust on cc.customer_id = cust.customer_id
    left join facilities r on o.restaurant_id = r.restaurant_id
)

select * from final
  );
