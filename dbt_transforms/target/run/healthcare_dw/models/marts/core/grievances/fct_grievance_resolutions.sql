
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_grievance_resolutions__dbt_tmp"
  
    as (
      

/*
    Support Resolutions Fact Table

    Tracks ticket resolution events with type, outcome, and compensation details.

    Grain: One row per resolution
*/

with resolutions as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolutions"
),

support_tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

resolution_types as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolution_types"
),

resolution_outcomes as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolution_outcomes"
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(r.resolution_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as resolution_sk,
        r.resolution_id,

        -- Foreign keys
        md5(cast(coalesce(cast(r.ticket_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as ticket_sk,
        r.ticket_id,
        md5(cast(coalesce(cast(st.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        st.customer_id,
        md5(cast(coalesce(cast(st.ticket_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_sk,
        st.ticket_id,
        md5(cast(coalesce(cast(st.category_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as category_sk,
        st.category_id,

        -- Date/Time keys
        date(r.created_at) as resolution_date,
        hour(r.created_at) * 60 + minute(r.created_at) as resolution_time,

        -- Resolution details
        r.resolution_type_id,
        rt.name as resolution_type,
        r.outcome_id,
        ro.name as resolution_outcome,
        r.agent_id as resolved_by,
        r.notes as resolution_notes,

        -- Compensation details (not available at resolution level)
        0 as compensation_amount,
        null as compensation_type,

        -- Ticket context
        st.subject as ticket_subject,
        st.priority_id as ticket_priority,
        st.status_id as ticket_status,

        -- Timing metrics
        r.created_at as resolved_at,
        st.created_at as ticket_created_at,
        st.first_response_at,
        datediff('minute', st.created_at, r.created_at) as total_resolution_time_minutes,
        datediff('hour', st.created_at, r.created_at) as total_resolution_time_hours,

        -- Resolution speed classification
        case
            when datediff('hour', st.created_at, r.created_at) <= 1 then 'Under 1 Hour'
            when datediff('hour', st.created_at, r.created_at) <= 4 then '1-4 Hours'
            when datediff('hour', st.created_at, r.created_at) <= 24 then '4-24 Hours'
            when datediff('hour', st.created_at, r.created_at) <= 72 then '1-3 Days'
            else 'Over 3 Days'
        end as resolution_speed_category,

        -- SLA compliance
        case
            when datediff('hour', st.created_at, r.created_at) <= 24 then true
            else false
        end as met_resolution_sla,

        -- Flags
        false as has_compensation,
        false as is_refund_resolution,
        false as is_credit_resolution,

        -- Compensation tier
        'No Compensation' as compensation_tier,

        -- Temporal attributes
        r.created_at,

        -- Metadata
        current_timestamp as dbt_updated_at

    from resolutions r
    left join support_tickets st on r.ticket_id = st.ticket_id
    left join resolution_types rt on r.resolution_type_id::VARCHAR = rt.resolution_type_id::VARCHAR
    left join resolution_outcomes ro on r.outcome_id = ro.outcome_id
)

select * from final
    );
  
  