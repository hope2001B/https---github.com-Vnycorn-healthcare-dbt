
  
  create view "food_delivery"."dev_intermediate"."int_grievances__by_channel__dbt_tmp" as (
    

/*
    Support Metrics by Channel

    Aggregates support performance metrics segmented by contact channel
    (e.g., chat, email, phone, in-app). Enables comparison of channel
    effectiveness for staffing and routing optimization.

    Grain: One row per channel per day
    Primary key: surrogate_key(channel, ticket_date)
*/

with tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

priorities as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_priorities"
),

escalations as (
    select * from "food_delivery"."dev_staging"."stg_grievances__escalations"
),

csat_surveys as (
    select * from "food_delivery"."dev_staging"."stg_grievances__patient_satisfaction_surveys"
),

channel_daily as (
    select
        t.channel,
        date(t.created_at) as ticket_date,

        -- Volume
        count(*) as total_tickets,
        count(case when t.resolved_at is not null then 1 end) as resolved_tickets,
        count(case when t.first_response_at is not null then 1 end) as responded_tickets,
        count(distinct t.customer_id) as unique_patients,

        -- Priority mix
        count(case when lower(p.name) in ('urgent', 'high') then 1 end) as high_urgency_tickets,

        -- Time metrics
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
        end) as median_resolution_minutes

    from tickets t
    left join priorities p on t.priority_id = p.priority_id
    group by t.channel, date(t.created_at)
),

channel_escalations as (
    select
        t.channel,
        date(e.escalated_at) as escalation_date,
        count(*) as total_escalations
    from escalations e
    inner join tickets t on e.ticket_id = t.ticket_id
    group by t.channel, date(e.escalated_at)
),

channel_csat as (
    select
        t.channel,
        date(s.completed_at) as survey_date,
        count(*) as total_surveys,
        avg(s.rating) as avg_csat_rating,
        count(case when s.rating >= 4 then 1 end) as satisfied_count
    from csat_surveys s
    inner join tickets t on s.ticket_id = t.ticket_id
    where s.completed_at is not null
    group by t.channel, date(s.completed_at)
),

final as (
    select
        


    MD5(
        COALESCE(CAST(cd.channel AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(cd.ticket_date AS VARCHAR), '_NULL_')
    )

 as channel_daily_key,
        cd.channel,
        cd.ticket_date,

        -- Volume
        cd.total_tickets,
        cd.resolved_tickets,
        cd.responded_tickets,
        cd.unique_patients,
        cd.high_urgency_tickets,

        -- Rates
        


    ROUND(
        CASE
            WHEN cd.total_tickets IS NULL OR cd.total_tickets = 0
            THEN 0
            ELSE (CAST(cd.resolved_tickets AS DOUBLE) / CAST(cd.total_tickets AS DOUBLE)) * 100
        END,
        2
    )

 as resolution_rate_pct,
        


    ROUND(
        CASE
            WHEN cd.total_tickets IS NULL OR cd.total_tickets = 0
            THEN 0
            ELSE (CAST(cd.responded_tickets AS DOUBLE) / CAST(cd.total_tickets AS DOUBLE)) * 100
        END,
        2
    )

 as response_rate_pct,

        -- Time metrics
        round(cd.avg_first_response_minutes, 2) as avg_first_response_minutes,
        round(cd.avg_resolution_minutes, 2) as avg_resolution_minutes,
        round(cd.median_resolution_minutes, 2) as median_resolution_minutes,

        -- Escalation metrics
        coalesce(ce.total_escalations, 0) as total_escalations,
        


    ROUND(
        CASE
            WHEN cd.total_tickets IS NULL OR cd.total_tickets = 0
            THEN 0
            ELSE (CAST(ce.total_escalations AS DOUBLE) / CAST(cd.total_tickets AS DOUBLE)) * 100
        END,
        2
    )

 as escalation_rate_pct,

        -- CSAT metrics
        coalesce(cc.total_surveys, 0) as total_csat_surveys,
        round(cc.avg_csat_rating, 2) as avg_csat_rating,
        


    ROUND(
        CASE
            WHEN cc.total_surveys IS NULL OR cc.total_surveys = 0
            THEN 0
            ELSE (CAST(cc.satisfied_count AS DOUBLE) / CAST(cc.total_surveys AS DOUBLE)) * 100
        END,
        2
    )

 as csat_satisfaction_rate_pct

    from channel_daily cd
    left join channel_escalations ce
        on cd.channel = ce.channel and cd.ticket_date = ce.escalation_date
    left join channel_csat cc
        on cd.channel = cc.channel and cd.ticket_date = cc.survey_date
)

select * from final
  );
