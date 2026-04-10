
  
  create view "food_delivery"."dev_intermediate"."int_appointments__hourly_summary__dbt_tmp" as (
    

/*
    Hourly Encounter Summary
    Grain: One row per hour timestamp
*/with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

encounter_items_agg as (
    select
        customer_id,                                    -- fixed: no order_id in claim_line_items
        count(*) as item_count,
        sum(units_of_service) as total_quantity
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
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

        


    CASE
        WHEN count(*) IS NULL OR count(*) = 0
        THEN 0
        ELSE CAST(sum(o.total_amount) AS DOUBLE) / CAST(count(*) AS DOUBLE)
    END

 as avg_encounter_value,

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

        -- fixed: was 11 and 14 resolving to empty string
        case
            when ho.hour_of_day between 6  and 10              then 'breakfast'
            when ho.hour_of_day between 11 and 14 then 'lunch'
            when ho.hour_of_day between 15 and 17              then 'afternoon'
            when ho.hour_of_day between 18 and 21 then 'dinner'
            when ho.hour_of_day between 21 and 23              then 'late_night'
            else 'off_peak'
        end as meal_period,

        case
            when ho.hour_of_day between 11 and 14
                or ho.hour_of_day between 18 and 21
            then true else false
        end as is_peak_hour,

        case when extract(dow from ho.encounter_date) in (0,6)
            then true else false end                 as is_weekend,
        strftime(ho.encounter_date, '%A')            as day_name,

        


    ROUND(
        CASE
            WHEN ho.total_orders IS NULL OR ho.total_orders = 0
            THEN 0
            ELSE (CAST(ho.cancelled_encounters AS DOUBLE) / CAST(ho.total_orders AS DOUBLE)) * 100
        END,
        2
    )

     as cancellation_rate_pct,
        


    ROUND(
        CASE
            WHEN ho.completed_encounters IS NULL OR ho.completed_encounters = 0
            THEN 0
            ELSE (CAST(ho.on_time_encounters AS DOUBLE) / CAST(ho.completed_encounters AS DOUBLE)) * 100
        END,
        2
    )

 as on_time_rate_pct,
        


    ROUND(
        CASE
            WHEN ho.total_orders IS NULL OR ho.total_orders = 0
            THEN 0
            ELSE (CAST(ho.encounters_with_discount AS DOUBLE) / CAST(ho.total_orders AS DOUBLE)) * 100
        END,
        2
    )

 as discount_penetration_pct,
        


    CASE
        WHEN ho.active_providers IS NULL OR ho.active_providers = 0
        THEN 0
        ELSE CAST(ho.total_orders AS DOUBLE) / CAST(ho.active_providers AS DOUBLE)
    END

             as encounters_per_provider,
        


    CASE
        WHEN ho.active_facilities IS NULL OR ho.active_facilities = 0
        THEN 0
        ELSE CAST(ho.total_orders AS DOUBLE) / CAST(ho.active_facilities AS DOUBLE)
    END

            as encounters_per_facility

    from hourly_encounters ho
)

select * from final
  );
