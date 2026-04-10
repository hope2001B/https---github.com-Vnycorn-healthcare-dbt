
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_procedures_monthly__dbt_tmp"
  
    as (
      

with encounter_items as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

monthly_items as (
    select
        oi.menu_item_id,
        oi.cpt_code,
        oi.cpt_description,
        date_trunc('month', oi.created_at)              as month_start,
        count(*)                                        as encounter_line_count,
        sum(oi.units_of_service)                        as total_quantity_sold,
        sum(oi.line_billed_amount)                      as total_revenue,    -- fixed: was billed_amount
        avg(oi.line_billed_amount)                      as avg_unit_price,   -- fixed: was billed_amount
        count(distinct oi.customer_id)                  as unique_patients,
        count(distinct o.restaurant_id)                 as facility_count
    from encounter_items oi
    left join encounters o on oi.customer_id = o.customer_id  -- fixed: join on customer_id
    group by oi.menu_item_id, oi.cpt_code, oi.cpt_description, date_trunc('month', oi.created_at)
),

final as (
    select
        menu_item_id,
        cpt_code                                        as procedure_id,
        cpt_description                                 as item_name,
        month_start,
        encounter_line_count,
        total_quantity_sold,
        round(total_revenue, 2)                         as total_revenue,
        round(avg_unit_price, 2)                        as avg_unit_price,
        unique_patients,
        facility_count,
        row_number() over (partition by month_start order by total_quantity_sold desc) as rank_by_quantity,
        row_number() over (partition by month_start order by total_revenue desc)       as rank_by_revenue,
        row_number() over (partition by month_start order by unique_patients desc)     as rank_by_popularity,
        lag(total_quantity_sold) over (partition by menu_item_id order by month_start) as prev_month_quantity,
        current_timestamp as dbt_updated_at
    from monthly_items
)

select * from final
    );
  
  