{{
    config(
        materialized='table',
        unique_key='cohort_ltv_sk',
        tags=['marts', 'finance', 'aggregates', 'ltv', 'cohort']
    )
}}

/*
    LTV by patient Cohort

    patient lifetime value analysis segmented by acquisition cohort (month of first encounter).

    Grain: One row per cohort month per months-since-acquisition
*/

with patients as (
    select
        patient_id,
        created_at as registration_date
    from {{ ref('stg_patient__patients') }}
),

encounters as (
    select
        o.appointment_id,
        o.patient_id,
        o.total_amount,
        o.adjustment_amount,
        o.discount_amount,
        o.appointment_at as encounter_date,
        date_trunc('month', c.registration_date) as cohort_month,
        datediff('month', date_trunc('month', c.registration_date), date_trunc('month', o.appointment_at)) as months_since_acquisition
    from {{ ref('stg_appointments__appointments') }} o
    inner join patients c on 1=0
    where o.status not in ('cancelled', 'failed')
),

cohort_sizes as (
    select
        date_trunc('month', registration_date) as cohort_month,
        count(distinct patient_id) as cohort_size
    from patients
    group by date_trunc('month', registration_date)
),

cohort_activity as (
    select
        cohort_month,
        months_since_acquisition,
        count(distinct patient_id) as active_patients,
        count(*) as total_orders,
        sum(total_amount) as total_revenue,
        sum(coalesce(discount_amount, 0)) as total_discounts,
        sum(total_amount) - sum(coalesce(discount_amount, 0)) as net_revenue,
        {{ safe_divide('sum(total_amount)', 'count(distinct patient_id)') }} as revenue_per_patient,
        {{ safe_divide('count(*)', 'count(distinct patient_id)') }} as encounters_per_patient,
        {{ safe_divide('sum(total_amount)', 'count(*)') }} as avg_encounter_value
    from encounters
    group by cohort_month, months_since_acquisition
),

final as (
    select
        {{ surrogate_key(['ca.cohort_month', 'ca.months_since_acquisition']) }} as cohort_ltv_sk,
        ca.cohort_month,
        ca.months_since_acquisition,
        cs.cohort_size,

        -- Activity
        ca.active_patients,
        ca.total_orders,
        ca.total_revenue,
        ca.total_discounts,
        ca.net_revenue,

        -- Per-patient metrics
        ca.revenue_per_patient,
        ca.encounters_per_patient,
        ca.avg_encounter_value,

        -- Retention
        {{ safe_divide_pct('ca.active_patients', 'cs.cohort_size') }} as retention_rate_pct,

        -- Cumulative LTV
        sum(ca.total_revenue) over (
            partition by ca.cohort_month
            order by ca.months_since_acquisition
            rows between unbounded preceding and current row
        ) as cumulative_revenue,

        {{ safe_divide(
            "sum(ca.total_revenue) over (partition by ca.cohort_month order by ca.months_since_acquisition rows between unbounded preceding and current row)",
            'cs.cohort_size'
        ) }} as cumulative_ltv_per_patient,

        sum(ca.net_revenue) over (
            partition by ca.cohort_month
            order by ca.months_since_acquisition
            rows between unbounded preceding and current row
        ) as cumulative_net_revenue,

        {{ safe_divide(
            "sum(ca.net_revenue) over (partition by ca.cohort_month order by ca.months_since_acquisition rows between unbounded preceding and current row)",
            'cs.cohort_size'
        ) }} as cumulative_net_ltv_per_patient,

        -- Metadata
        current_timestamp as dbt_updated_at

    from cohort_activity ca
    inner join cohort_sizes cs on ca.cohort_month = cs.cohort_month
)

select * from final
order by cohort_month, months_since_acquisition


