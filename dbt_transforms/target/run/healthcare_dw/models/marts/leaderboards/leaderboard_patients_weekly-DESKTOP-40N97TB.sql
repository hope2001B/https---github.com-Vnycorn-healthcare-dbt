
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_patients_weekly__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top patients Weekly

    Ranks patients by encounter count and total spend for the most recent
    complete week. Used for loyalty programs and VIP identification.

    Grain: One row per patient per week
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where status not in ('cancelled', 'failed')
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

weekly_patient_encounters as (
    select
        o.customer_id,
        date_trunc('week', o.created_at) as week_start,
        count(*) as encounter_count,
        sum(o.total_amount) as total_spend,
        avg(o.total_amount) as avg_encounter_value,
        sum(null::numeric) as total_tips,
        count(distinct o.restaurant_id) as unique_facilities
    from encounters o
    group by o.customer_id, date_trunc('week', o.created_at)
),

ranked as (
    select
        wco.*,
        c.first_name,
        c.last_name,
        row_number() over (partition by wco.week_start order by wco.total_spend desc) as rank_by_spend,
        row_number() over (partition by wco.week_start order by wco.encounter_count desc) as rank_by_encounters,

        -- Previous week comparison
        lag(wco.total_spend) over (partition by wco.customer_id order by wco.week_start) as prev_week_spend,
        lag(wco.encounter_count) over (partition by wco.customer_id order by wco.week_start) as prev_week_encounters

    from weekly_patient_encounters wco
    inner join patients c on wco.customer_id = c.customer_id
),

final as (
    select
        customer_id,
        first_name,
        last_name,
        week_start,
        encounter_count,
        round(total_spend, 2) as total_spend,
        round(avg_encounter_value, 2) as avg_encounter_value,
        round(total_tips, 2) as total_tips,
        unique_facilities,
        rank_by_spend,
        rank_by_encounters,

        -- Change from previous week
        coalesce(prev_week_spend, 0) as prev_week_spend,
        coalesce(prev_week_encounters, 0) as prev_week_encounters,
        round(total_spend - coalesce(prev_week_spend, 0), 2) as spend_change,

        current_timestamp as dbt_updated_at

    from ranked
)

select * from final
    );
  
  