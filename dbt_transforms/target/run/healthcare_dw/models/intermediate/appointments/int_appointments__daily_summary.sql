
  
  create view "food_delivery"."dev_intermediate"."int_appointments__daily_summary__dbt_tmp" as (
    

/*
    Daily Encounter Summary
    Grain: One row per calendar date
*/with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

encounter_status as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointment_status_events"
),

encounter_timestamps as (
    select
        order_id,
        min(case when new_status = 'scheduled'  then event_timestamp end) as scheduled_at,
        min(case when new_status = 'completed'  then event_timestamp end) as completed_at,
        min(case when new_status = 'cancelled'  then event_timestamp end) as cancelled_at
    from encounter_status
    group by order_id
),

encounter_items_agg as (
    select
        customer_id,                                    -- fixed: no order_id in claim_line_items
        count(*) as item_count,
        sum(units_of_service) as total_quantity
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
    group by customer_id
),

daily_encounters as (
    select
        date(o.appointment_at) as encounter_date,

        count(*)                                                            as total_orders,
        count(case when o.status = 'completed'  then 1 end)                as completed_encounters,
        count(case when o.status = 'cancelled'  then 1 end)                as cancelled_encounters,
        count(case when o.status not in ('completed','cancelled') then 1 end) as in_progress_encounters,

        count(case when o.encounter_type = 'encounter' then 1 end)         as encounter_encounters,
        count(case when o.encounter_type = 'pickup'    then 1 end)         as pickup_encounters,
        count(case when o.channel = 'app' then 1 end)                      as app_encounters,
        count(case when o.channel = 'web' then 1 end)                      as web_encounters,

        sum(o.total_amount)                                                 as gross_revenue,
        sum(o.adjustment_amount)                                            as subtotal_revenue,
        sum(o.total_amount - coalesce(o.discount_amount, 0))               as net_revenue,
        cast(null as numeric)                                               as total_tax,
        sum(o.total_amount)                                                 as total_encounter_fees,
        cast(null as numeric)                                               as total_service_fees,
        cast(null as numeric)                                               as total_tips,
        sum(o.discount_amount)                                              as total_discounts,

        


    CASE
        WHEN count(*) IS NULL OR count(*) = 0
        THEN 0
        ELSE CAST(sum(o.total_amount) AS DOUBLE) / CAST(count(*) AS DOUBLE)
    END

               as avg_encounter_value,
        


    CASE
        WHEN count(*) IS NULL OR count(*) = 0
        THEN 0
        ELSE CAST(sum(o.adjustment_amount) AS DOUBLE) / CAST(count(*) AS DOUBLE)
    END

          as avg_subtotal,
        median(o.total_amount)                                              as median_encounter_value,
        min(o.total_amount)                                                 as min_encounter_value,
        max(o.total_amount)                                                 as max_encounter_value,

        count(distinct o.customer_id)                                       as unique_patients,
        count(distinct o.restaurant_id)                                     as unique_facilities,
        count(distinct o.driver_id)                                         as unique_providers,

        


    CASE
        WHEN count(distinct o.customer_id) IS NULL OR count(distinct o.customer_id) = 0
        THEN 0
        ELSE CAST(count(*) AS DOUBLE) / CAST(count(distinct o.customer_id) AS DOUBLE)
    END

     as avg_encounters_per_patient,

        avg(oi.item_count)                                                  as avg_items_per_encounter,
        sum(oi.total_quantity)                                              as total_items_sold,

        count(case when o.discount_amount > 0 then 1 end)                  as encounters_with_discount,
        count(case when o.insurance_plan_code is not null then 1 end)      as encounters_with_promo,
        count(case when o.is_scheduled then 1 end)                         as scheduled_encounters,

        -- fixed: was 11 and 14 which resolved to empty string
        count(case
            when extract(hour from o.appointment_at) between 11 and 14
                or extract(hour from o.appointment_at) between 18 and 21
            then 1
        end) as peak_hour_encounters,

        avg(o.actual_duration_minutes)                                      as avg_wait_time_minutes,
        avg(o.distance_miles)                                               as avg_encounter_distance_miles,
        count(case when o.actual_duration_minutes <= o.estimated_duration_minutes + 5 then 1 end) as on_time_encounters,

        


    ROUND(
        CASE
            WHEN count(*) IS NULL OR count(*) = 0
            THEN 0
            ELSE (CAST(count(case when o.status = 'cancelled' then 1 end) AS DOUBLE) / CAST(count(*) AS DOUBLE)) * 100
        END,
        2
    )

 as cancellation_rate_pct

    from encounters o
    left join encounter_items_agg oi on o.customer_id = oi.customer_id     -- fixed: join on customer_id
    group by date(o.appointment_at)
),

final as (
    select
        daily_ord.*,
        extract(dow from daily_ord.encounter_date)                          as day_of_week,
        strftime(daily_ord.encounter_date, '%A')                            as day_name,
        case when extract(dow from daily_ord.encounter_date) in (0,6)
            then true else false end                                         as is_weekend,

        


    ROUND(
        CASE
            WHEN daily_ord.completed_encounters IS NULL OR daily_ord.completed_encounters = 0
            THEN 0
            ELSE (CAST(daily_ord.on_time_encounters AS DOUBLE) / CAST(daily_ord.completed_encounters AS DOUBLE)) * 100
        END,
        2
    )

 as on_time_encounter_rate_pct,
        


    ROUND(
        CASE
            WHEN daily_ord.total_orders IS NULL OR daily_ord.total_orders = 0
            THEN 0
            ELSE (CAST(daily_ord.encounters_with_discount AS DOUBLE) / CAST(daily_ord.total_orders AS DOUBLE)) * 100
        END,
        2
    )

   as discount_penetration_pct,

        daily_ord.encounter_date - interval 1 day                          as prev_day,
        daily_ord.encounter_date - interval 7 day                          as prev_week_same_day,
        date_trunc('week',  daily_ord.encounter_date)                      as week_start,
        date_trunc('month', daily_ord.encounter_date)                      as month_start

    from daily_encounters daily_ord
)

select * from final
  );
