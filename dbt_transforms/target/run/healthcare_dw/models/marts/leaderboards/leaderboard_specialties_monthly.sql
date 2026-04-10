
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_specialties_monthly__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top specialtys Monthly

    Monthly specialty rankings by encounter volume and revenue.

    Grain: One row per facility type per month
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where 1=1 -- status filter removed
),

facilities as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

monthly_specialty as (
    select
        cast(null as varchar) as specialty_type,
        date_trunc('month', o.appointment_at) as month_start,
        count(*) as encounter_count,
        sum(o.total_amount) as total_revenue,
        avg(o.total_amount) as avg_encounter_value,
        count(distinct o.customer_id) as unique_patients,
        count(distinct o.restaurant_id) as active_facilities
    from encounters o
    inner join facilities r on o.restaurant_id = r.restaurant_id
    group by cast(null as varchar), date_trunc('month', o.appointment_at)
),

final as (
    select
        specialty_type,
        month_start,
        encounter_count,
        round(total_revenue, 2) as total_revenue,
        round(avg_encounter_value, 2) as avg_encounter_value,
        unique_patients,
        active_facilities,

        row_number() over (partition by month_start order by encounter_count desc) as rank_by_encounters,
        row_number() over (partition by month_start order by total_revenue desc) as rank_by_revenue,

        -- Month-over-month
        lag(encounter_count) over (partition by specialty_type order by month_start) as prev_month_encounters,
        lag(total_revenue) over (partition by specialty_type order by month_start) as prev_month_revenue,

        current_timestamp as dbt_updated_at

    from monthly_specialty
)

select * from final
    );
  
  