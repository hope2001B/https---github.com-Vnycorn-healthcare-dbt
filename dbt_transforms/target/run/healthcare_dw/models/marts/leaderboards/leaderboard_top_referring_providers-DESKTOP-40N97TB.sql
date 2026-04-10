
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_top_referring_providers__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top Tipping patients

    Ranks patients by tip generosity, including total tips,
    average tip percentage, and tipping frequency.

    Grain: One row per patient
*/

with tips as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where status not in ('cancelled', 'failed')
),

patient_tip_stats as (
    select
        t.customer_id,
        count(*) as total_tips,
        sum(t.tip_amount) as total_copay_amount,
        avg(t.tip_amount) as avg_copay_amount,
        max(t.tip_amount) as max_copay_amount,
        avg(null::numeric) as avg_tip_percentage,
        max(null::numeric) as max_tip_percentage,
        min(t.created_at) as first_tip_at,
        max(t.created_at) as last_tip_at
    from tips t
    where t.tip_amount > 0
    group by t.customer_id
),

patient_encounters as (
    select
        customer_id,
        count(*) as total_encounters,
        sum(total_amount) as total_spend
    from encounters
    group by customer_id
),

final as (
    select
        cts.customer_id,
        c.first_name,
        c.last_name,
        cts.total_tips,
        round(cts.total_copay_amount, 2) as total_copay_amount,
        round(cts.avg_copay_amount, 2) as avg_copay_amount,
        round(cts.max_copay_amount, 2) as max_copay_amount,
        round(cts.avg_tip_percentage, 2) as avg_tip_percentage,
        round(cts.max_tip_percentage, 2) as max_tip_percentage,
        coalesce(co.total_encounters, 0) as total_encounters,
        round(coalesce(co.total_spend, 0), 2) as total_spend,

        -- Tipping frequency
        round(


    CASE
        WHEN coalesce(co.total_encounters, 0) IS NULL OR coalesce(co.total_encounters, 0) = 0
        THEN 0
        ELSE CAST(cts.total_tips AS DOUBLE) / CAST(coalesce(co.total_encounters, 0) AS DOUBLE)
    END

 * 100, 2) as tip_frequency_pct,

        -- Tip as % of total spend
        round(


    CASE
        WHEN coalesce(co.total_spend, 0) IS NULL OR coalesce(co.total_spend, 0) = 0
        THEN 0
        ELSE CAST(cts.total_copay_amount AS DOUBLE) / CAST(coalesce(co.total_spend, 0) AS DOUBLE)
    END

 * 100, 2) as tips_pct_of_spend,

        row_number() over (order by cts.total_copay_amount desc) as rank_by_total_tips,
        row_number() over (order by cts.avg_tip_percentage desc, cts.total_tips desc) as rank_by_generosity,
        row_number() over (order by cts.total_tips desc) as rank_by_frequency,

        current_timestamp as dbt_updated_at

    from patient_tip_stats cts
    inner join patients c on cts.customer_id = c.customer_id
    left join patient_encounters co on cts.customer_id = co.customer_id
)

select * from final
    );
  
  