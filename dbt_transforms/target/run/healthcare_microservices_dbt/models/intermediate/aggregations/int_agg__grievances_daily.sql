
  
  create view "healthcare"."dev_intermediate"."int_agg__grievances_daily__dbt_tmp" as (
    

/*
    Daily Support Ticket Aggregation

    Aggregates support ticket activity on a daily grain including ticket
    volume, resolution metrics, and response time analysis. Used for
    patient service dashboards and SLA monitoring.

    Grain: One row per day
*/

with tickets as (
    select * from "healthcare"."dev_staging"."stg_grievances__grievance_tickets"
),

encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

daily_tickets as (
    select
        date(t.created_at) as ticket_date,

        -- Volume metrics
        count(distinct t.ticket_id) as total_tickets_created,
        count(distinct t.patient_id) as unique_patients_with_tickets,
        count(distinct t.appointment_id) as unique_encounters_with_tickets,

        -- Resolution metrics
        count(distinct case when t.resolved_at is not null then t.ticket_id end) as tickets_resolved,
        count(distinct case when t.resolved_at is null then t.ticket_id end) as tickets_unresolved,

        -- Resolution rate
        


    ROUND(
        CASE
            WHEN count(distinct t.ticket_id) IS NULL OR count(distinct t.ticket_id) = 0
            THEN 0
            ELSE (CAST(count(distinct case when t.resolved_at is not null then t.ticket_id end) AS DOUBLE) / CAST(count(distinct t.ticket_id) AS DOUBLE)) * 100
        END,
        2
    )

 as resolution_rate_pct,

        -- Resolution time (for tickets resolved)
        avg(case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
        end) as avg_resolution_time_minutes,
        min(case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
        end) as min_resolution_time_minutes,
        max(case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
        end) as max_resolution_time_minutes,
        percentile_cont(0.5) within group (order by case
            when t.resolved_at is not null
            then date_diff('minute', t.created_at, t.resolved_at)
        end) as median_resolution_time_minutes,

        -- Same-day resolution
        count(distinct case
            when t.resolved_at is not null
                and date(t.resolved_at) = date(t.created_at)
            then t.ticket_id
        end) as same_day_resolutions,
        


    ROUND(
        CASE
            WHEN count(distinct case when t.resolved_at is not null then t.ticket_id end) IS NULL OR count(distinct case when t.resolved_at is not null then t.ticket_id end) = 0
            THEN 0
            ELSE (CAST(count(distinct case when t.resolved_at is not null and date(t.resolved_at) = date(t.created_at) then t.ticket_id end) AS DOUBLE) / CAST(count(distinct case when t.resolved_at is not null then t.ticket_id end) AS DOUBLE)) * 100
        END,
        2
    )

 as same_day_resolution_rate_pct

    from tickets t
    group by date(t.created_at)
),

daily_encounter_context as (
    select
        date(created_at) as encounter_date,
        count(distinct appointment_id) as total_encounters_scheduled
    from encounters
    group by date(created_at)
),

final as (
    select
        


    MD5(
        COALESCE(CAST(dt.ticket_date AS VARCHAR), '_NULL_')
    )

 as daily_support_key,
        dt.ticket_date,
        extract(year from dt.ticket_date) as ticket_year,
        extract(month from dt.ticket_date) as ticket_month,
        extract(dow from dt.ticket_date) as day_of_week,
        dayname(dt.ticket_date) as day_name,

        -- Volume
        dt.total_tickets_created,
        dt.unique_patients_with_tickets,
        dt.unique_encounters_with_tickets,

        -- Resolution
        dt.tickets_resolved,
        dt.tickets_unresolved,
        dt.resolution_rate_pct,

        -- Resolution time
        round(dt.avg_resolution_time_minutes, 2) as avg_resolution_time_minutes,
        round(dt.min_resolution_time_minutes, 2) as min_resolution_time_minutes,
        round(dt.max_resolution_time_minutes, 2) as max_resolution_time_minutes,
        round(dt.median_resolution_time_minutes, 2) as median_resolution_time_minutes,

        -- Same-day resolution
        dt.same_day_resolutions,
        dt.same_day_resolution_rate_pct,

        -- Ticket-to-encounter ratio
        coalesce(doc.total_encounters_scheduled, 0) as total_encounters_scheduled,
        


    ROUND(
        CASE
            WHEN doc.total_encounters_scheduled IS NULL OR doc.total_encounters_scheduled = 0
            THEN 0
            ELSE (CAST(dt.total_tickets_created AS DOUBLE) / CAST(doc.total_encounters_scheduled AS DOUBLE)) * 100
        END,
        2
    )

 as ticket_to_encounter_rate_pct

    from daily_tickets dt
    left join daily_encounter_context doc
        on dt.ticket_date = doc.encounter_date
)

select * from final
  );
