
  
  create view "food_delivery"."dev_intermediate"."int_grievances__patient_satisfaction_analysis__dbt_tmp" as (
    

/*
    CSAT Survey Analysis

    Enriches CSAT survey responses with ticket context, resolution details,
    and derived satisfaction metrics. Supports analysis of what drives patient
    satisfaction and correlations between resolution quality and survey scores.

    Grain: One row per CSAT survey
    Primary key: survey_id
*/

with surveys as (
    select * from "food_delivery"."dev_staging"."stg_grievances__patient_satisfaction_surveys"
),

tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_categories"
),

priorities as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_priorities"
),

resolutions as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolutions"
),

resolution_outcomes as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolution_outcomes"
),

-- Get the latest resolution per ticket
latest_resolution as (
    select
        r.ticket_id,
        r.resolution_type_id,
        r.outcome_id,
        ro.name as outcome_name,
        r.agent_id as resolving_agent_id,
        row_number() over (partition by r.ticket_id order by r.created_at desc) as rn
    from resolutions r
    left join resolution_outcomes ro on r.outcome_id = ro.outcome_id
),

final as (
    select
        -- Survey identifiers
        s.survey_id,
        


    MD5(
        COALESCE(CAST(s.survey_id AS VARCHAR), '_NULL_')
    )

 as survey_key,
        s.ticket_id,
        s.customer_id,

        -- Ratings
        s.rating,
        s.agent_rating,
        s.would_recommend,
        s.feedback,

        -- Satisfaction classification
        case
            when s.rating >= 4 then 'satisfied'
            when s.rating = 3 then 'neutral'
            when s.rating <= 2 then 'dissatisfied'
            else 'unknown'
        end as satisfaction_tier,

        case
            when s.rating = 5 then 'promoter'
            when s.rating = 4 then 'passive'
            when s.rating <= 3 then 'detractor'
            else 'unknown'
        end as nps_category,

        case when s.feedback is not null and s.feedback != '' then true else false end as has_feedback,

        -- Ticket context
        t.category_id,
        cat.name as category_name,
        t.priority_id,
        pri.name as priority_name,
        t.channel,

        -- Resolution context
        lr.outcome_name as resolution_outcome,
        lr.resolving_agent_id,

        -- Time metrics
        t.created_at as ticket_created_at,
        t.resolved_at as ticket_resolved_at,
        s.sent_at as survey_sent_at,
        s.completed_at as survey_completed_at,

        -- Survey response time (minutes from sent to completed)
        case
            when s.completed_at is not null and s.sent_at is not null
            then date_diff('minute', s.sent_at, s.completed_at)
            else null
        end as survey_response_minutes,

        -- Resolution time for correlation analysis
        case
            when t.resolved_at is not null and t.created_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
            else null
        end as ticket_resolution_minutes,

        -- Date dimensions
        date(s.completed_at) as survey_date

    from surveys s
    left join tickets t on s.ticket_id = t.ticket_id
    left join categories cat on t.category_id = cat.category_id
    left join priorities pri on t.priority_id = pri.priority_id
    left join latest_resolution lr on s.ticket_id = lr.ticket_id and lr.rn = 1
)

select * from final
  );
