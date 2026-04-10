{{
    config(
        materialized='view',
        tags=['intermediate', 'encounters', 'summary', 'hourly']
    )
}}

/*
    Hourly Encounter Summary
    Grain: One row per hour timestamp
*/

{%- set peak_start = 11 -%}
{%- set peak_end = 14 -%}
{%- set dinner_start = 18 -%}
{%- set dinner_end = 21 -%}

with encounters as (
    select * from {{ ref('stg_appointments__appointments') }}
),

encounter_items_agg as (
    select
        customer_id,                                    -- fixed: no order_id in claim_line_items
        count(*) as item_count,
        sum(units_of_service) as total_quantity
    from {{ ref('stg_claims__claim_line_items') }}
    group by customer_id
),

hourly_encounters as (
    select
        date_trunc('hour', o.appointment_at)        as encounter_hour_timestamp,
        date(o.appointment_at)                      as encounter_date,
        extract(hour from o.appointment_at)         as hour_of_day,

        count(*)                                    as total_orders,
        count(case when o.status = 'completed' then 1 end) as completed_encounters,
        count(case when o.status = 'cancelled' then 1 end) as cancelled_encounters,

        count(case when o.encounter_type = 'encounter' then 1 end) as encounter_encounters,
        count(case when o.encounter_type = 'pickup'    then 1 end) as pickup_encounters,

        sum(o.total_amount)                         as gross_revenue,
        sum(o.total_amount - coalesce(o.discount_amount, 0)) as net_revenue,
        cast(null as numeric)                       as total_tips,
        sum(o.discount_amount)                      as total_discounts,

        {{ safe_divide('sum(o.total_amount)', 'count(*)') }} as avg_encounter_value,

        count(distinct o.customer_id)               as unique_patients,
        count(distinct o.restaurant_id)             as active_facilities,
        count(distinct o.driver_id)                 as active_providers,

        avg(oi.item_count)                          as avg_items_per_encounter,
        avg(o.actual_duration_minutes)              as avg_wait_time_minutes,
        avg(o.distance_miles)                       as avg_encounter_distance_miles,

        count(case
            when o.actual_duration_minutes is not null
                and o.estimated_duration_minutes is not null
                and o.actual_duration_minutes <= o.estimated_duration_minutes + 5
            then 1
        end) as on_time_encounters,

        count(case when o.is_scheduled then 1 end)  as scheduled_encounters,
        count(case when o.discount_amount > 0 then 1 end) as encounters_with_discount

    from encounters o
    left join encounter_items_agg oi on o.customer_id = oi.customer_id     -- fixed: join on customer_id
    group by
        date_trunc('hour', o.appointment_at),
        date(o.appointment_at),
        extract(hour from o.appointment_at)
),

final as (
    select
        ho.*,

        -- fixed: was {{ peak_start }} and {{ peak_end }} resolving to empty string
        case
            when ho.hour_of_day between 6  and 10              then 'breakfast'
            when ho.hour_of_day between {{ peak_start }} and {{ peak_end }} then 'lunch'
            when ho.hour_of_day between 15 and 17              then 'afternoon'
            when ho.hour_of_day between {{ dinner_start }} and {{ dinner_end }} then 'dinner'
            when ho.hour_of_day between 21 and 23              then 'late_night'
            else 'off_peak'
        end as meal_period,

        case
            when ho.hour_of_day between {{ peak_start }} and {{ peak_end }}
                or ho.hour_of_day between {{ dinner_start }} and {{ dinner_end }}
            then true else false
        end as is_peak_hour,

        case when extract(dow from ho.encounter_date) in (0,6)
            then true else false end                 as is_weekend,
        strftime(ho.encounter_date, '%A')            as day_name,

        {{ safe_divide_pct('ho.cancelled_encounters', 'ho.total_orders') }}     as cancellation_rate_pct,
        {{ safe_divide_pct('ho.on_time_encounters', 'ho.completed_encounters') }} as on_time_rate_pct,
        {{ safe_divide_pct('ho.encounters_with_discount', 'ho.total_orders') }} as discount_penetration_pct,
        {{ safe_divide('ho.total_orders', 'ho.active_providers') }}             as encounters_per_provider,
        {{ safe_divide('ho.total_orders', 'ho.active_facilities') }}            as encounters_per_facility

    from hourly_encounters ho
)

select * from final
