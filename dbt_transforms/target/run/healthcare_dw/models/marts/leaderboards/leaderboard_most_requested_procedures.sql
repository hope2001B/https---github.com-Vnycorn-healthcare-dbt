
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_most_requested_procedures__dbt_tmp"
  
    as (
      

with encounter_items as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

item_stats as (
    select
        oi.menu_item_id,
        oi.cpt_code,
        oi.cpt_description,
        count(*)                                        as total_encounter_lines,
        sum(oi.units_of_service)                        as total_quantity_sold,
        sum(oi.line_billed_amount)                      as total_revenue,    -- fixed: was billed_amount
        avg(oi.line_billed_amount)                      as avg_unit_price,   -- fixed: was billed_amount
        count(distinct oi.customer_id)                  as unique_patients,
        count(distinct o.restaurant_id)                 as available_at_facilities,
        count(distinct date(oi.created_at))             as days_with_sales,
        min(oi.created_at)                              as first_sold_at,
        max(oi.created_at)                              as last_sold_at,
        sum(case when oi.created_at >= current_timestamp - interval '30' day
            then oi.units_of_service else 0 end)        as quantity_last_30d,
        sum(case when oi.created_at >= current_timestamp - interval '7' day
            then oi.units_of_service else 0 end)        as quantity_last_7d
    from encounter_items oi
    left join encounters o on oi.customer_id = o.customer_id  -- fixed: join on customer_id
    group by oi.menu_item_id, oi.cpt_code, oi.cpt_description
),

final as (
    select
        menu_item_id,
        cpt_code                                        as procedure_id,   -- fixed: was procedure_id (doesn't exist)
        cpt_description                                 as item_name,      -- fixed: was item_name (doesn't exist)
        total_encounter_lines,
        total_quantity_sold,
        round(total_revenue, 2)                         as total_revenue,
        round(avg_unit_price, 2)                        as avg_unit_price,
        unique_patients,
        available_at_facilities,
        days_with_sales,
        first_sold_at,
        last_sold_at,
        quantity_last_30d,
        quantity_last_7d,
        round(


    CASE
        WHEN days_with_sales IS NULL OR days_with_sales = 0
        THEN 0
        ELSE CAST(total_quantity_sold AS DOUBLE) / CAST(days_with_sales AS DOUBLE)
    END

, 1) as avg_daily_quantity,
        row_number() over (order by total_quantity_sold desc) as rank_by_quantity,
        row_number() over (order by total_revenue desc)       as rank_by_revenue,
        row_number() over (order by unique_patients desc)     as rank_by_reach,
        row_number() over (order by quantity_last_7d desc)    as rank_by_trending,
        current_timestamp as dbt_updated_at
    from item_stats
)

select * from final
    );
  
  