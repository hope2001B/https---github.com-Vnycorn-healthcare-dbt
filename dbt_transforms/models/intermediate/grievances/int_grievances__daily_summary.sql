{{
    config(
        materialized='view',
        tags=['intermediate', 'support', 'daily']
    )
}}

/*
    Daily Support Summary

    Aggregates support ticket metrics on a daily grain including volume,
    resolution rates, average response/resolution times, escalation counts,
    and CSAT scores. This is the primary time-series model for tracking
    support team operational health.

    Grain: One row per day
    Primary key: ticket_date
*/

with tickets as (
    select * from {{ ref('stg_grievances__grievance_tickets') }}
),

priorities as (
    select * from {{ ref('stg_grievances__ticket_priorities') }}
),

escalations as (
    select * from {{ ref('stg_grievances__escalations') }}
),

csat_surveys as (
    select * from {{ ref('stg_grievances__patient_satisfaction_surveys') }}
),

daily_tickets as (
    select
        date(t.created_at) as ticket_date,

        -- Volume metrics
        count(*) as total_tickets,
        count(case when t.resolved_at is not null then 1 end) as resolved_tickets,
        count(case when t.first_response_at is not null then 1 end) as responded_tickets,

        -- Priority breakdown
        count(case when lower(p.name) = 'urgent' then 1 end) as urgent_tickets,
        count(case when lower(p.name) = 'high' then 1 end) as high_priority_tickets,
        count(case when lower(p.name) = 'medium' then 1 end) as medium_priority_tickets,
        count(case when lower(p.name) = 'low' then 1 end) as low_priority_tickets,

        -- Channel breakdown
        count(distinct t.channel) as unique_channels,
        count(distinct t.customer_id) as unique_patients,

        -- Time metrics (only for resolved tickets)
        avg(case
            when t.first_response_at is not null
            then date_diff('minute', t.created_at, t.first_response_at)
        end) as avg_first_response_minutes,

        avg(case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
        end) as avg_resolution_minutes,

        median(case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
        end) as median_resolution_minutes,

        -- Percentile metrics
        percentile_cont(0.90) within group (order by
            case when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at) end
        ) as p90_resolution_minutes

    from tickets t
    left join priorities p on t.priority_id = p.priority_id
    group by date(t.created_at)
),

daily_escalations as (
    select
        date(e.escalated_at) as escalation_date,
        count(*) as total_escalations,
        count(case when e.resolved_at is not null then 1 end) as resolved_escalations
    from escalations e
    group by date(e.escalated_at)
),

daily_csat as (
    select
        date(s.completed_at) as survey_date,
        count(*) as total_surveys,
        avg(s.rating) as avg_csat_rating,
        count(case when s.rating >= 4 then 1 end) as satisfied_count,
        count(case when s.rating <= 2 then 1 end) as dissatisfied_count,
        avg(s.agent_rating) as avg_agent_rating
    from csat_surveys s
    where s.completed_at is not null
    group by date(s.completed_at)
),

final as (
    select
        {{ surrogate_key(['dt.ticket_date']) }} as daily_support_key,
        dt.ticket_date,
        extract(year from dt.ticket_date) as year,
        extract(month from dt.ticket_date) as month,
        dayname(dt.ticket_date) as day_name,
        dayofweek(dt.ticket_date) as day_of_week,

        -- Volume
        dt.total_tickets,
        dt.resolved_tickets,
        dt.responded_tickets,
        dt.unique_patients,

        -- Resolution rate
        {{ safe_divide_pct('dt.resolved_tickets', 'dt.total_tickets') }} as resolution_rate_pct,
        {{ safe_divide_pct('dt.responded_tickets', 'dt.total_tickets') }} as response_rate_pct,

        -- Priority breakdown
        dt.urgent_tickets,
        dt.high_priority_tickets,
        dt.medium_priority_tickets,
        dt.low_priority_tickets,

        -- Time metrics
        round(dt.avg_first_response_minutes, 2) as avg_first_response_minutes,
        round(dt.avg_resolution_minutes, 2) as avg_resolution_minutes,
        round(dt.median_resolution_minutes, 2) as median_resolution_minutes,
        round(dt.p90_resolution_minutes, 2) as p90_resolution_minutes,

        -- Escalations
        coalesce(de.total_escalations, 0) as total_escalations,
        {{ safe_divide_pct('de.total_escalations', 'dt.total_tickets') }} as escalation_rate_pct,

        -- CSAT
        coalesce(dc.total_surveys, 0) as total_csat_surveys,
        round(dc.avg_csat_rating, 2) as avg_csat_rating,
        {{ safe_divide_pct('dc.satisfied_count', 'dc.total_surveys') }} as csat_satisfaction_rate_pct,
        round(dc.avg_agent_rating, 2) as avg_agent_rating

    from daily_tickets dt
    left join daily_escalations de on dt.ticket_date = de.escalation_date
    left join daily_csat dc on dt.ticket_date = dc.survey_date
)

select * from final

