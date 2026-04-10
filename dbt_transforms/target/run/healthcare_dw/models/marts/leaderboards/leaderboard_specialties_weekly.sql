
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_specialties_weekly__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top specialtys Weekly

    Ranks facility types/specialtys by encounter volume and revenue per week.

    Grain: One row per facility type per week
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where 1=1 -- status filter removed
),

facilities as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

weekly_specialty as (
    select
        cast(null as varchar) as specialty_type,
        date_trunc('week', o.appointment_at) as week_start,
        count(*) as encounter_count,
        sum(o.total_amount) as total_revenue,
        avg(o.total_amount) as avg_encounter_value,
        count(distinct o.customer_id) as unique_patients,
        count(distinct o.restaurant_id) as active_facilities
    from encounters o
    inner join facilities r on o.restaurant_id = r.restaurant_id
    group by cast(null as varchar), date_trunc('week', o.appointment_at)
),

final as (
    select
        specialty_type,
        week_start,
        encounter_count,
        round(total_revenue, 2) as total_revenue,
        round(avg_encounter_value, 2) as avg_encounter_value,
        unique_patients,
        active_facilities,

        row_number() over (partition by week_start order by encounter_count desc) as rank_by_encounters,
        row_number() over (partition by week_start order by total_revenue desc) as rank_by_revenue,
        row_number() over (partition by week_start order by unique_patients desc) as rank_by_popularity,

        current_timestamp as dbt_updated_at

    from weekly_specialty
)

select * from final
    );
  
  