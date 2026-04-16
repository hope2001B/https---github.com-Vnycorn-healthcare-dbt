{{
    config(
        materialized='view',
        tags=['intermediate', 'support', 'sla']
    )
}}

/*
    SLA Compliance Tracking

    Measures compliance with service level agreements for first response time
    and resolution time. SLA targets are defined by ticket priority. This model
    enables monitoring of support operational health and SLA breach patterns.

    Grain: One row per support ticket
    Primary key: ticket_id
*/

{% set sla_targets = {
    'urgent':   {'first_response_minutes': 15,  'resolution_minutes': 120},
    'high':     {'first_response_minutes': 30,  'resolution_minutes': 240},
    'medium':   {'first_response_minutes': 60,  'resolution_minutes': 480},
    'low':      {'first_response_minutes': 120, 'resolution_minutes': 1440}
} %}

with tickets as (
    select * from {{ ref('stg_grievances__grievance_tickets') }}
),

priorities as (
    select * from {{ ref('stg_grievances__ticket_priorities') }}
),

categories as (
    select * from {{ ref('stg_grievances__ticket_categories') }}
),

ticket_metrics as (
    select
        t.ticket_id,
        t.patient_id,
        t.appointment_id,
        t.category_id,
        cat.name as category_name,
        t.priority_id,
        lower(pri.name) as priority_name,
        t.channel,
        t.created_at,
        t.first_response_at,
        t.resolved_at,

        -- Actual response times
        case
            when t.first_response_at is not null
            then date_diff('minute', t.created_at, t.first_response_at)
            else null
        end as actual_first_response_minutes,

        case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
            else null
        end as actual_resolution_minutes,

        -- SLA targets based on priority
        case lower(pri.name)
            {% for priority, targets in sla_targets.items() %}
            when '{{ priority }}' then {{ targets['first_response_minutes'] }}
            {% endfor %}
            else 120
        end as sla_first_response_target_minutes,

        case lower(pri.name)
            {% for priority, targets in sla_targets.items() %}
            when '{{ priority }}' then {{ targets['resolution_minutes'] }}
            {% endfor %}
            else 1440
        end as sla_resolution_target_minutes

    from tickets t
    left join priorities pri on t.priority_id = pri.priority_id
    left join categories cat on t.category_id = cat.category_id
),

final as (
    select
        ticket_id,
        {{ surrogate_key(['ticket_id']) }} as ticket_sla_key,
        patient_id,
        appointment_id,
        category_id,
        category_name,
        priority_id,
        priority_name,
        channel,

        -- Actual times
        actual_first_response_minutes,
        actual_resolution_minutes,

        -- SLA targets
        sla_first_response_target_minutes,
        sla_resolution_target_minutes,

        -- First response SLA compliance
        case
            when actual_first_response_minutes is null then 'pending'
            when actual_first_response_minutes <= sla_first_response_target_minutes then 'met'
            else 'breached'
        end as first_response_sla_status,

        case
            when actual_first_response_minutes is not null
            then actual_first_response_minutes - sla_first_response_target_minutes
            else null
        end as first_response_sla_variance_minutes,

        -- Resolution SLA compliance
        case
            when actual_resolution_minutes is null then 'pending'
            when actual_resolution_minutes <= sla_resolution_target_minutes then 'met'
            else 'breached'
        end as resolution_sla_status,

        case
            when actual_resolution_minutes is not null
            then actual_resolution_minutes - sla_resolution_target_minutes
            else null
        end as resolution_sla_variance_minutes,

        -- Combined SLA status
        case
            when actual_first_response_minutes is null or actual_resolution_minutes is null then 'pending'
            when actual_first_response_minutes <= sla_first_response_target_minutes
                 and actual_resolution_minutes <= sla_resolution_target_minutes then 'fully_compliant'
            when actual_first_response_minutes <= sla_first_response_target_minutes then 'response_compliant_only'
            when actual_resolution_minutes <= sla_resolution_target_minutes then 'resolution_compliant_only'
            else 'fully_breached'
        end as overall_sla_status,

        -- Timestamps
        created_at,
        first_response_at,
        resolved_at,
        date(created_at) as ticket_date

    from ticket_metrics
)

select * from final

