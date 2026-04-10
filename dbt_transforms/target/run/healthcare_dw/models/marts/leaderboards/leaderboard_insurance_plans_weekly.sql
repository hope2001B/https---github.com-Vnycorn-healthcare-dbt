
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_insurance_plans_weekly__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top Promo Codes Weekly

    Ranks encounters with discounts by their discount impact weekly.
    Uses the discount_amount field from encounters as proxy for promo usage.

    Grain: One row per encounter source per week (proxy for promo channel)
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where 1=1 -- status filter removed
      and discount_amount > 0
),

weekly_promos as (
    select
        channel as promo_channel,
        date_trunc('week', created_at) as week_start,
        count(*) as encounters_with_discount,
        sum(discount_amount) as total_discount_given,
        sum(total_amount) as total_encounter_value,
        avg(discount_amount) as avg_discount,
        avg(total_amount) as avg_encounter_value,
        count(distinct customer_id) as unique_patients
    from encounters
    group by channel, date_trunc('week', created_at)
),

final as (
    select
        promo_channel,
        week_start,
        encounters_with_discount,
        round(total_discount_given, 2) as total_discount_given,
        round(total_encounter_value, 2) as total_encounter_value,
        round(avg_discount, 2) as avg_discount,
        round(avg_encounter_value, 2) as avg_encounter_value,
        unique_patients,
        round(


    CASE
        WHEN total_encounter_value IS NULL OR total_encounter_value = 0
        THEN 0
        ELSE CAST(total_discount_given AS DOUBLE) / CAST(total_encounter_value AS DOUBLE)
    END

 * 100, 2) as discount_rate_pct,
        round(


    CASE
        WHEN encounters_with_discount IS NULL OR encounters_with_discount = 0
        THEN 0
        ELSE CAST(total_encounter_value - total_discount_given AS DOUBLE) / CAST(encounters_with_discount AS DOUBLE)
    END

, 2) as net_revenue_per_encounter,

        row_number() over (partition by week_start order by encounters_with_discount desc) as rank_by_usage,
        row_number() over (partition by week_start order by total_encounter_value desc) as rank_by_revenue,

        current_timestamp as dbt_updated_at

    from weekly_promos
)

select * from final
    );
  
  