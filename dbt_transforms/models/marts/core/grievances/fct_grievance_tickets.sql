{{
    config(
        materialized='table',
        unique_key='ticket_sk',
        tags=['marts', 'core', 'facts', 'support']
    )
}}

/*
    Support Tickets Fact Table

    patient support ticket tracking and resolution metrics.

    Grain: One row per support ticket
*/

with support_tickets as (
    select * from {{ ref('stg_grievances__grievance_tickets') }}
    -- will add incremental once we have more data and want to optimize
     {# {% if is_incremental() %}
    where updated_at >= (select max(dbt_updated_at) from {{ this }})
    {% endif %} #}
),

ticket_messages as (
    select * from {{ ref('stg_grievances__ticket_messages') }}
),

resolutions as (
    select * from {{ ref('stg_grievances__resolutions') }}
),

escalations as (
    select * from {{ ref('stg_grievances__escalations') }}
),

ticket_metrics as (
    select
        ticket_id,
        count(*) as message_count,
        min(created_at) as first_message_at,
        max(created_at) as last_message_at
    from ticket_messages
    group by ticket_id
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['st.ticket_id']) }} as ticket_sk,
        st.ticket_id,
        
        -- Foreign keys
        {{ dbt_utils.generate_surrogate_key(['st.customer_id']) }} as patient_sk,
        st.customer_id,
        {{ dbt_utils.generate_surrogate_key(['st.ticket_id']) }} as encounter_sk,
        st.ticket_id,
        {{ dbt_utils.generate_surrogate_key(['st.category_id']) }} as category_sk,
        st.category_id,
        
        -- Date key
        date(st.created_at) as ticket_date,
        -- Ticket details
        st.ticket_id as ticket_number,
        st.subject as ticket_subject,
        st.description as ticket_description,
        -- ticket_subcategory not available
        st.priority_id as ticket_priority,
        st.status_id as ticket_status,
        
        -- Timing metrics
        st.created_at,
        st.first_response_at,
        st.resolved_at,
        
        datediff('minute', st.created_at, st.first_response_at) as first_response_time_minutes,
        datediff('minute', st.created_at, st.resolved_at) as resolution_time_minutes,
        
        -- Message counts
        tm.message_count,
        tm.first_message_at,
        tm.last_message_at,
        
        -- Escalation
        e.escalation_id,
        e.escalated_at,
        case when e.escalation_id is not null then true else false end as is_escalated,
        
        -- SLA compliance
        case when datediff('minute', st.created_at, st.first_response_at) <= 15 then true else false end as met_first_response_sla,
        case when datediff('hour', st.created_at, st.resolved_at) <= 24 then true else false end as met_resolution_sla,
        
        -- Flags
        case when st.status_id = 3 then true else false end as is_resolved,
        case when st.status_id = 4 then true else false end as is_closed,
        
        -- Temporal attributes
        st.updated_at,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from support_tickets st
    left join ticket_metrics tm on st.ticket_id = tm.ticket_id
    left join resolutions r on st.ticket_id = r.ticket_id
    left join escalations e on st.ticket_id = e.ticket_id
)

select * from final

