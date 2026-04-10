
  
  create view "food_delivery"."dev_intermediate"."int_grievances__resolution_metrics__dbt_tmp" as (
    

/*
    Resolution Metrics

    Computes resolution time distributions, resolution rates, and outcome
    analysis for support tickets. Joins resolutions with their types and
    outcomes to provide a comprehensive view of how tickets are resolved.

    Grain: One row per resolution
    Primary key: resolution_id
*/

with resolutions as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolutions"
),

resolution_types as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolution_types"
),

resolution_outcomes as (
    select * from "food_delivery"."dev_staging"."stg_grievances__resolution_outcomes"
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

final as (
    select
        -- Resolution identifiers
        r.resolution_id,
        


    MD5(
        COALESCE(CAST(r.resolution_id AS VARCHAR), '_NULL_')
    )

 as resolution_key,
        r.ticket_id,
        r.agent_id,

        -- Resolution classification
        r.resolution_type_id,
        rt.name as resolution_type_name,
        r.outcome_id,
        ro.name as outcome_name,
        r.notes as resolution_notes,

        -- Ticket context
        t.customer_id,
        t.order_id,
        t.category_id,
        cat.name as category_name,
        t.priority_id,
        pri.name as priority_name,
        t.channel,

        -- Time metrics
        t.created_at as ticket_created_at,
        t.first_response_at,
        t.resolved_at,
        r.created_at as resolution_created_at,

        -- Resolution time (minutes from ticket creation to resolution record)
        case
            when r.created_at is not null and t.created_at is not null
            then date_diff('minute', t.created_at, r.created_at)
            else null
        end as time_to_resolution_minutes,

        -- Resolution time (hours)
        case
            when r.created_at is not null and t.created_at is not null
            then round(date_diff('minute', t.created_at, r.created_at) / 60.0, 2)
            else null
        end as time_to_resolution_hours,

        -- First response time (minutes)
        case
            when t.first_response_at is not null and t.created_at is not null
            then date_diff('minute', t.created_at, t.first_response_at)
            else null
        end as first_response_minutes,

        -- Resolution speed tier
        case
            when date_diff('minute', t.created_at, r.created_at) <= 30 then 'immediate'
            when date_diff('minute', t.created_at, r.created_at) <= 120 then 'fast'
            when date_diff('minute', t.created_at, r.created_at) <= 480 then 'standard'
            when date_diff('minute', t.created_at, r.created_at) <= 1440 then 'slow'
            else 'very_slow'
        end as resolution_speed_tier,

        -- Date dimensions
        date(r.created_at) as resolution_date

    from resolutions r
    left join resolution_types rt on r.resolution_type_id = rt.resolution_type_id
    left join resolution_outcomes ro on r.outcome_id = ro.outcome_id
    left join tickets t on r.ticket_id = t.ticket_id
    left join categories cat on t.category_id = cat.category_id
    left join priorities pri on t.priority_id = pri.priority_id
)

select * from final
  );
