
  
  create view "healthcare"."dev_intermediate"."int_agg__healthcare_platform_daily__dbt_tmp" as (
    

/*
    Daily Platform-Wide KPIs

    Comprehensive daily snapshot of all platform-wide key performance indicators.
    Combines encounters, patients, providers, revenue, and support metrics
    into a single daily summary for executive dashboards and reporting.

    Grain: One row per day
*/

with encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

encounters_joined as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select * from "healthcare"."dev_staging"."stg_patient__patients"
),

providers as (
    select * from "healthcare"."dev_staging"."stg_provider__providers"
),

payments as (
    select * from "healthcare"."dev_staging"."stg_claims__claims"
),

support_tickets as (
    select * from "healthcare"."dev_staging"."stg_grievances__grievance_tickets"
),

-- encounter revenue/volume KPIs
daily_encounters as (
    select
        date(created_at) as kpi_date,
        count(distinct appointment_id) as total_orders,
        count(distinct case when status = 'completed' then appointment_id end) as completed_encounters,
        count(distinct case when status = 'cancelled' then appointment_id end) as cancelled_encounters,
        count(distinct patient_id) as encountering_patients,
        count(distinct facility_id) as active_facilities,
        count(distinct provider_id) as utilized_providers,
        coalesce(sum(total_amount), 0) as gross_merchandise_value,
        coalesce(sum(adjustment_amount), 0) as total_food_subtotal,
        coalesce(sum(total_amount), 0) as total_encounter_fees,
        coalesce(sum(cast(null as numeric)), 0) as total_service_fees,
        coalesce(sum(cast(null as numeric)), 0) as total_tips,
        coalesce(sum(cast(null as numeric)), 0) as total_tax,
        coalesce(sum(discount_amount), 0) as total_discounts,
        coalesce(sum(total_amount), 0) - coalesce(sum(discount_amount), 0) as net_revenue
    from encounters
    group by date(created_at)
),

-- encounter timing/distance/SLA KPIs (renamed from duplicate daily_encounters)
daily_encounter_metrics as (
    select
        date(created_at) as kpi_date,
        count(distinct appointment_id) as total_orders,
        count(distinct case when status = 'completed' then appointment_id end) as completed_encounters,
        count(distinct provider_id) as active_providers,
        avg(case when status = 'completed' then actual_duration_minutes end) as avg_wait_time_minutes,
        percentile_cont(0.5) within group (order by case when status = 'completed' then actual_duration_minutes end) as median_wait_time_minutes,
        percentile_cont(0.9) within group (order by case when status = 'completed' then actual_duration_minutes end) as p90_wait_time_minutes,
        avg(case when status = 'completed' then distance_miles end) as avg_encounter_distance_miles,
        sum(case when status = 'completed' then distance_miles else 0 end) as total_distance_covered_miles,
        count(distinct case
            when status = 'completed'
                and actual_duration_minutes <= estimated_duration_minutes
            then appointment_id
        end) as on_time_encounters
    from encounters
    group by date(created_at)
),

-- New signups
daily_signups as (
    select
        date(created_at) as kpi_date,
        count(distinct patient_id) as new_patient_signups
    from patients
    group by date(created_at)
),

-- New provider registrations
daily_provider_signups as (
    select
        date(created_at) as kpi_date,
        count(distinct provider_id) as new_provider_signups
    from providers
    group by date(created_at)
),

-- Payment KPIs
daily_payments as (
    select
        date(created_at) as kpi_date,
        count(distinct claim_id) as total_payments,
        count(distinct case when claim_status = 'paid' then claim_id end) as successful_payments,
        count(distinct case when claim_status = 'denied' then claim_id end) as failed_payments,
        coalesce(sum(case when claim_status = 'paid' then billed_amount end), 0) as total_payment_volume
    from payments
    group by date(created_at)
),

-- Support KPIs
daily_support as (
    select
        date(created_at) as kpi_date,
        count(distinct ticket_id) as total_support_tickets,
        count(distinct case when resolved_at is not null then ticket_id end) as resolved_tickets,
        avg(case
            when resolved_at is not null
            then date_diff('minute', created_at, resolved_at)
        end) as avg_resolution_time_minutes
    from support_tickets
    group by date(created_at)
),

final as (
    select
        


    MD5(
        COALESCE(CAST(d_encounters.kpi_date AS VARCHAR), '_NULL_')
    )

 as daily_platform_key,
        d_encounters.kpi_date,
        extract(year from d_encounters.kpi_date) as kpi_year,
        extract(month from d_encounters.kpi_date) as kpi_month,
        extract(dow from d_encounters.kpi_date) as day_of_week,
        dayname(d_encounters.kpi_date) as day_name,

        -- === encounter KPIs ===
        d_encounters.total_orders,
        d_encounters.completed_encounters,
        d_encounters.cancelled_encounters,
        


    ROUND(
        CASE
            WHEN d_encounters.total_orders IS NULL OR d_encounters.total_orders = 0
            THEN 0
            ELSE (CAST(d_encounters.completed_encounters AS DOUBLE) / CAST(d_encounters.total_orders AS DOUBLE)) * 100
        END,
        2
    )

 as encounter_completion_rate_pct,
        


    ROUND(
        CASE
            WHEN d_encounters.total_orders IS NULL OR d_encounters.total_orders = 0
            THEN 0
            ELSE (CAST(d_encounters.cancelled_encounters AS DOUBLE) / CAST(d_encounters.total_orders AS DOUBLE)) * 100
        END,
        2
    )

 as encounter_cancellation_rate_pct,

        -- === REVENUE KPIs ===
        d_encounters.gross_merchandise_value,
        d_encounters.total_food_subtotal,
        d_encounters.total_encounter_fees,
        d_encounters.total_service_fees,
        d_encounters.total_tips,
        d_encounters.total_tax,
        d_encounters.total_discounts,
        d_encounters.net_revenue,
        d_encounters.total_encounter_fees + d_encounters.total_service_fees as platform_fee_revenue,
        


    CASE
        WHEN d_encounters.total_orders IS NULL OR d_encounters.total_orders = 0
        THEN 0
        ELSE CAST(d_encounters.gross_merchandise_value AS DOUBLE) / CAST(d_encounters.total_orders AS DOUBLE)
    END

 as avg_encounter_value,
        


    CASE
        WHEN d_encounters.encountering_patients IS NULL OR d_encounters.encountering_patients = 0
        THEN 0
        ELSE CAST(d_encounters.net_revenue AS DOUBLE) / CAST(d_encounters.encountering_patients AS DOUBLE)
    END

 as revenue_per_patient,
        


    ROUND(
        CASE
            WHEN d_encounters.gross_merchandise_value IS NULL OR d_encounters.gross_merchandise_value = 0
            THEN 0
            ELSE (CAST(d_encounters.total_discounts AS DOUBLE) / CAST(d_encounters.gross_merchandise_value AS DOUBLE)) * 100
        END,
        2
    )

 as discount_rate_pct,

        -- === patient KPIs ===
        d_encounters.encountering_patients,
        coalesce(ds.new_patient_signups, 0) as new_patient_signups,
        


    CASE
        WHEN d_encounters.encountering_patients IS NULL OR d_encounters.encountering_patients = 0
        THEN 0
        ELSE CAST(d_encounters.total_orders AS DOUBLE) / CAST(d_encounters.encountering_patients AS DOUBLE)
    END

 as encounters_per_patient,

        -- === facility KPIs ===
        d_encounters.active_facilities,
        


    CASE
        WHEN d_encounters.active_facilities IS NULL OR d_encounters.active_facilities = 0
        THEN 0
        ELSE CAST(d_encounters.total_orders AS DOUBLE) / CAST(d_encounters.active_facilities AS DOUBLE)
    END

 as encounters_per_facility,
        


    CASE
        WHEN d_encounters.active_facilities IS NULL OR d_encounters.active_facilities = 0
        THEN 0
        ELSE CAST(d_encounters.gross_merchandise_value AS DOUBLE) / CAST(d_encounters.active_facilities AS DOUBLE)
    END

 as gmv_per_facility,

        -- === encounter timing KPIs ===
        coalesce(dd.total_orders, 0) as total_timed_orders,
        coalesce(dd.completed_encounters, 0) as completed_timed_encounters,
        round(dd.avg_wait_time_minutes, 2) as avg_wait_time_minutes,
        round(dd.median_wait_time_minutes, 2) as median_wait_time_minutes,
        round(dd.p90_wait_time_minutes, 2) as p90_wait_time_minutes,
        round(dd.avg_encounter_distance_miles, 2) as avg_encounter_distance_miles,
        round(dd.total_distance_covered_miles, 2) as total_distance_covered_miles,
        coalesce(dd.on_time_encounters, 0) as on_time_encounters,
        


    ROUND(
        CASE
            WHEN dd.completed_encounters IS NULL OR dd.completed_encounters = 0
            THEN 0
            ELSE (CAST(dd.on_time_encounters AS DOUBLE) / CAST(dd.completed_encounters AS DOUBLE)) * 100
        END,
        2
    )

 as on_time_encounter_rate_pct,
        


    ROUND(
        CASE
            WHEN dd.total_orders IS NULL OR dd.total_orders = 0
            THEN 0
            ELSE (CAST(dd.completed_encounters AS DOUBLE) / CAST(dd.total_orders AS DOUBLE)) * 100
        END,
        2
    )

 as encounter_completion_rate_pct2,

        -- === provider KPIs ===
        d_encounters.utilized_providers,
        coalesce(dd.active_providers, 0) as active_encounter_providers,
        coalesce(dds.new_provider_signups, 0) as new_provider_signups,
        


    CASE
        WHEN dd.active_providers IS NULL OR dd.active_providers = 0
        THEN 0
        ELSE CAST(dd.completed_encounters AS DOUBLE) / CAST(dd.active_providers AS DOUBLE)
    END

 as encounters_per_provider,

        -- === PAYMENT KPIs ===
        coalesce(dp.total_payments, 0) as total_payments,
        coalesce(dp.successful_payments, 0) as successful_payments,
        coalesce(dp.failed_payments, 0) as failed_payments,
        coalesce(dp.total_payment_volume, 0) as total_payment_volume,
        


    ROUND(
        CASE
            WHEN dp.total_payments IS NULL OR dp.total_payments = 0
            THEN 0
            ELSE (CAST(dp.successful_payments AS DOUBLE) / CAST(dp.total_payments AS DOUBLE)) * 100
        END,
        2
    )

 as payment_success_rate_pct,

        -- === SUPPORT KPIs ===
        coalesce(dsu.total_support_tickets, 0) as total_support_tickets,
        coalesce(dsu.resolved_tickets, 0) as resolved_tickets,
        round(dsu.avg_resolution_time_minutes, 2) as avg_resolution_time_minutes,
        


    ROUND(
        CASE
            WHEN d_encounters.total_orders IS NULL OR d_encounters.total_orders = 0
            THEN 0
            ELSE (CAST(dsu.total_support_tickets AS DOUBLE) / CAST(d_encounters.total_orders AS DOUBLE)) * 100
        END,
        2
    )

 as ticket_to_encounter_rate_pct,
        


    ROUND(
        CASE
            WHEN dsu.total_support_tickets IS NULL OR dsu.total_support_tickets = 0
            THEN 0
            ELSE (CAST(dsu.resolved_tickets AS DOUBLE) / CAST(dsu.total_support_tickets AS DOUBLE)) * 100
        END,
        2
    )

 as ticket_resolution_rate_pct

    from daily_encounters d_encounters
    left join daily_encounter_metrics dd          -- fixed: was self-join on duplicate CTE name
        on d_encounters.kpi_date = dd.kpi_date
    left join daily_signups ds
        on d_encounters.kpi_date = ds.kpi_date
    left join daily_provider_signups dds
        on d_encounters.kpi_date = dds.kpi_date
    left join daily_payments dp
        on d_encounters.kpi_date = dp.kpi_date
    left join daily_support dsu
        on d_encounters.kpi_date = dsu.kpi_date
)

select * from final
  );
