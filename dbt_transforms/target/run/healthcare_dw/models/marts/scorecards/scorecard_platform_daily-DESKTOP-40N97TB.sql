
  
    
    

    create  table
      "food_delivery"."dev_marts"."scorecard_platform_daily__dbt_tmp"
  
    as (
      

/*
    Scorecard: Platform Daily

    Daily platform health scorecard combining key metrics across all
    domains: encounters, encounters, finance, patients, and support.
    Used as the single source of truth for daily standups.

    Grain: One row per date
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where claim_status = 'approved' and actual_duration_minutes is not null
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

refunds as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_refunds"
),

daily_encounters as (
    select
        date(created_at) as metric_date,
        avg(actual_duration_minutes) as avg_wait_minutes,
        percentile_cont(0.50) within group (order by actual_duration_minutes) as p50_wait_minutes,
        count(case when actual_duration_minutes <= estimated_duration_minutes + 5 then 1 end) as on_time_encounters,
        count(*) as encounter_count
    from encounters
    group by date(created_at)
),

daily_new_patients as (
    select
        date(created_at) as metric_date,
        count(*) as new_signups
    from patients
    group by date(created_at)
),

daily_tickets as (
    select
        date(created_at) as metric_date,
        count(*) as new_tickets,
        count(case when resolved_at is not null then 1 end) as resolved_tickets
    from tickets
    group by date(created_at)
),

daily_refunds as (
    select
        date(created_at) as metric_date,
        sum(billed_amount) as refund_total
    from refunds
    where claim_status = 'approved'
    group by date(created_at)
),

final as (
    select
        d_encounters.metric_date,
        date_trunc('week', d_encounters.metric_date) as week_start,

        -- encounters
        d_encounters.total_encounters,
        d_encounters.completed_encounters,
        d_encounters.cancelled_encounters,
        round(d_encounters.gmv, 2) as gmv,
        round(d_encounters.avg_encounter_value, 2) as avg_encounter_value,

        -- Marketplace participants
        d_encounters.unique_patients,
        d_encounters.active_facilities,
        d_encounters.active_providers,

        -- encounter performance
        round(coalesce(dd.avg_wait_minutes, 0), 1) as avg_wait_minutes,
        round(coalesce(dd.p50_wait_minutes, 0), 1) as p50_wait_minutes,
        round(


    CASE
        WHEN coalesce(dd.encounter_count, 0) IS NULL OR coalesce(dd.encounter_count, 0) = 0
        THEN 0
        ELSE CAST(coalesce(dd.on_time_encounters, 0) AS DOUBLE) / CAST(coalesce(dd.encounter_count, 0) AS DOUBLE)
    END

 * 100, 2) as on_time_rate_pct,

        -- Growth
        coalesce(dnc.new_signups, 0) as new_signups,

        -- Rates
        round(


    CASE
        WHEN d_encounters.total_encounters IS NULL OR d_encounters.total_encounters = 0
        THEN 0
        ELSE CAST(d_encounters.completed_encounters AS DOUBLE) / CAST(d_encounters.total_encounters AS DOUBLE)
    END

 * 100, 2) as fulfillment_rate_pct,
        round(


    CASE
        WHEN d_encounters.total_encounters IS NULL OR d_encounters.total_encounters = 0
        THEN 0
        ELSE CAST(d_encounters.cancelled_encounters AS DOUBLE) / CAST(d_encounters.total_encounters AS DOUBLE)
    END

 * 100, 2) as cancellation_rate_pct,

        -- Support
        coalesce(dt.new_tickets, 0) as new_support_tickets,
        coalesce(dt.resolved_tickets, 0) as resolved_support_tickets,
        round(


    CASE
        WHEN d_encounters.total_encounters IS NULL OR d_encounters.total_encounters = 0
        THEN 0
        ELSE CAST(coalesce(dt.new_tickets, 0) AS DOUBLE) / CAST(d_encounters.total_encounters AS DOUBLE)
    END

 * 100, 2) as ticket_rate_pct,

        -- Refunds
        round(coalesce(drf.refund_total, 0), 2) as refund_total,

        -- Overall platform health indicator
        case
            when 


    CASE
        WHEN d_encounters.total_encounters IS NULL OR d_encounters.total_encounters = 0
        THEN 0
        ELSE CAST(d_encounters.completed_encounters AS DOUBLE) / CAST(d_encounters.total_encounters AS DOUBLE)
    END

 >= 0.95
                 and 


    CASE
        WHEN coalesce(dd.encounter_count, 1) IS NULL OR coalesce(dd.encounter_count, 1) = 0
        THEN 0
        ELSE CAST(coalesce(dd.on_time_encounters, 0) AS DOUBLE) / CAST(coalesce(dd.encounter_count, 1) AS DOUBLE)
    END

 >= 0.90
            then 'healthy'
            when 


    CASE
        WHEN d_encounters.total_encounters IS NULL OR d_encounters.total_encounters = 0
        THEN 0
        ELSE CAST(d_encounters.completed_encounters AS DOUBLE) / CAST(d_encounters.total_encounters AS DOUBLE)
    END

 >= 0.90
                 and 


    CASE
        WHEN coalesce(dd.encounter_count, 1) IS NULL OR coalesce(dd.encounter_count, 1) = 0
        THEN 0
        ELSE CAST(coalesce(dd.on_time_encounters, 0) AS DOUBLE) / CAST(coalesce(dd.encounter_count, 1) AS DOUBLE)
    END

 >= 0.85
            then 'good'
            when 


    CASE
        WHEN d_encounters.total_encounters IS NULL OR d_encounters.total_encounters = 0
        THEN 0
        ELSE CAST(d_encounters.completed_encounters AS DOUBLE) / CAST(d_encounters.total_encounters AS DOUBLE)
    END

 >= 0.85
            then 'fair'
            else 'attention_needed'
        end as platform_health_status,

        current_timestamp as dbt_updated_at

    from daily_encounters d_encounters
    left join daily_encounters dd on d_encounters.metric_date = dd.metric_date
    left join daily_new_patients dnc on d_encounters.metric_date = dnc.metric_date
    left join daily_tickets dt on d_encounters.metric_date = dt.metric_date
    left join daily_refunds drf on d_encounters.metric_date = drf.metric_date
)

select * from final
    );
  
  