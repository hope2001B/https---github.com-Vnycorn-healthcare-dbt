
  
  create view "food_delivery"."dev_intermediate"."int_grievances__by_category__dbt_tmp" as (
    

/*
    Support Metrics by Category

    Aggregates support performance metrics segmented by ticket category.
    Enables identification of which issue types drive the most volume,
    have the longest resolution times, or the lowest satisfaction scores.

    Grain: One row per category per day
    Primary key: surrogate_key(category_id, ticket_date)
*/

with tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_categories"
),

escalations as (
    select * from "food_delivery"."dev_staging"."stg_grievances__escalations"
),

csat_surveys as (
    select * from "food_delivery"."dev_staging"."stg_grievances__patient_satisfaction_surveys"
),

category_daily as (
    select
        t.category_id,
        cat.name as category_name,
        date(t.created_at) as ticket_date,

        -- Volume
        count(*) as total_tickets,
        count(case when t.resolved_at is not null then 1 end) as resolved_tickets,
        count(distinct t.customer_id) as unique_patients,
        count(distinct t.order_id) as unique_encounters_affected,

        -- Channel breakdown within category
        count(distinct t.channel) as channel_count,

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
    left join categories cat on t.category_id = cat.category_id
    group by t.category_id, cat.name, date(t.created_at)
),

category_escalations as (
    select
        t.category_id,
        date(e.escalated_at) as escalation_date,
        count(*) as total_escalations
    from escalations e
    inner join tickets t on e.ticket_id = t.ticket_id
    group by t.category_id, date(e.escalated_at)
),

category_csat as (
    select
        t.category_id,
        date(s.completed_at) as survey_date,
        count(*) as total_surveys,
        avg(s.rating) as avg_csat_rating,
        count(case when s.rating >= 4 then 1 end) as satisfied_count,
        count(case when s.rating <= 2 then 1 end) as dissatisfied_count
    from csat_surveys s
    inner join tickets t on s.ticket_id = t.ticket_id
    where s.completed_at is not null
    group by t.category_id, date(s.completed_at)
),

final as (
    select
        


    MD5(
        COALESCE(CAST(cd.category_id AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(cd.ticket_date AS VARCHAR), '_NULL_')
    )

 as category_daily_key,
        cd.category_id,
        cd.category_name,
        cd.ticket_date,

        -- Volume
        cd.total_tickets,
        cd.resolved_tickets,
        cd.unique_patients,
        cd.unique_encounters_affected,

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

 as csat_satisfaction_rate_pct,
        


    ROUND(
        CASE
            WHEN cc.total_surveys IS NULL OR cc.total_surveys = 0
            THEN 0
            ELSE (CAST(cc.dissatisfied_count AS DOUBLE) / CAST(cc.total_surveys AS DOUBLE)) * 100
        END,
        2
    )

 as csat_dissatisfaction_rate_pct

    from category_daily cd
    left join category_escalations ce
        on cd.category_id = ce.category_id and cd.ticket_date = ce.escalation_date
    left join category_csat cc
        on cd.category_id = cc.category_id and cd.ticket_date = cc.survey_date
)

select * from final
  );
