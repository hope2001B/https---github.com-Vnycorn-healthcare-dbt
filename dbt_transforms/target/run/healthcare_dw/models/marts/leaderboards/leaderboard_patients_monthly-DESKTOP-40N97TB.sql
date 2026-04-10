
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_patients_monthly__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top patients Monthly

    Ranks patients by encounter count and total spend per month.

    Grain: One row per patient per month
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where status not in ('cancelled', 'failed')
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

monthly_patient_encounters as (
    select
        o.customer_id,
        date_trunc('month', o.created_at) as month_start,
        count(*) as encounter_count,
        sum(o.total_amount) as total_spend,
        avg(o.total_amount) as avg_encounter_value,
        sum(null::numeric) as total_tips,
        count(distinct o.restaurant_id) as unique_facilities,
        count(distinct date(o.created_at)) as active_days
    from encounters o
    group by o.customer_id, date_trunc('month', o.created_at)
),

ranked as (
    select
        mco.*,
        c.first_name,
        c.last_name,
        row_number() over (partition by mco.month_start order by mco.total_spend desc) as rank_by_spend,
        row_number() over (partition by mco.month_start order by mco.encounter_count desc) as rank_by_encounters,
        lag(mco.total_spend) over (partition by mco.customer_id order by mco.month_start) as prev_month_spend,
        lag(mco.encounter_count) over (partition by mco.customer_id order by mco.month_start) as prev_month_encounters
    from monthly_patient_encounters mco
    inner join patients c on mco.customer_id = c.customer_id
),

final as (
    select
        customer_id,
        first_name,
        last_name,
        month_start,
        encounter_count,
        active_days,
        round(total_spend, 2) as total_spend,
        round(avg_encounter_value, 2) as avg_encounter_value,
        round(total_tips, 2) as total_tips,
        unique_facilities,
        rank_by_spend,
        rank_by_encounters,
        round(coalesce(prev_month_spend, 0), 2) as prev_month_spend,
        round(


    CASE
        WHEN coalesce(prev_month_spend, 0) IS NULL OR coalesce(prev_month_spend, 0) = 0
        THEN 0
        ELSE CAST(total_spend - coalesce(prev_month_spend, 0) AS DOUBLE) / CAST(coalesce(prev_month_spend, 0) AS DOUBLE)
    END

 * 100, 2) as mom_spend_growth_pct,

        current_timestamp as dbt_updated_at

    from ranked
)

select * from final
    );
  
  