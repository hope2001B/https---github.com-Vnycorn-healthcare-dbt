
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_time__dbt_tmp"
  
    as (
      

/*
    Time Dimension

    Time of day dimension with meal periods and peak hour indicators.

    Grain: One row per minute of day (1440 rows)
*/

with time_spine as (
    select 
        unnest(range(1440)) as minute_of_day
),

time_attributes as (
    select
        -- Primary key
        md5(cast(coalesce(cast(minute_of_day as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as time_sk,
        
        -- Time components
        minute_of_day,
        floor(minute_of_day / 60) as hour_of_day,
        mod(minute_of_day, 60) as minute_of_hour,
        
        -- Formatted time
        lpad(floor(minute_of_day / 60)::varchar, 2, '0') || ':' || 
        lpad(mod(minute_of_day, 60)::varchar, 2, '0') as time_24hr,
        
        case 
            when floor(minute_of_day / 60) = 0 then '12:' || lpad(mod(minute_of_day, 60)::varchar, 2, '0') || ' AM'
            when floor(minute_of_day / 60) < 12 then 
                lpad(floor(minute_of_day / 60)::varchar, 2, '0') || ':' || 
                lpad(mod(minute_of_day, 60)::varchar, 2, '0') || ' AM'
            when floor(minute_of_day / 60) = 12 then 
                '12:' || lpad(mod(minute_of_day, 60)::varchar, 2, '0') || ' PM'
            else 
                lpad((floor(minute_of_day / 60) - 12)::varchar, 2, '0') || ':' || 
                lpad(mod(minute_of_day, 60)::varchar, 2, '0') || ' PM'
        end as time_12hr,
        
        -- Meal periods
        case
            when floor(minute_of_day / 60) between 6 and 10 then 'Breakfast'
            when floor(minute_of_day / 60) between 11 and 14 then 'Lunch'
            when floor(minute_of_day / 60) between 15 and 16 then 'Afternoon Snack'
            when floor(minute_of_day / 60) between 17 and 21 then 'Dinner'
            when floor(minute_of_day / 60) between 22 and 23 then 'Late Night'
            else 'Overnight'
        end as meal_period,
        
        -- Day parts
        case
            when floor(minute_of_day / 60) between 0 and 5 then 'Early Morning'
            when floor(minute_of_day / 60) between 6 and 11 then 'Morning'
            when floor(minute_of_day / 60) between 12 and 17 then 'Afternoon'
            when floor(minute_of_day / 60) between 18 and 21 then 'Evening'
            else 'Night'
        end as day_part,
        
        -- Peak hour flags (lunch rush: 11:30-13:30, dinner rush: 18:00-20:00)
        case 
            when minute_of_day between 690 and 810 then true  -- 11:30-13:30
            when minute_of_day between 1080 and 1200 then true  -- 18:00-20:00
            else false
        end as is_peak_hour,
        
        -- Business hours flag (6 AM - 11 PM)
        case 
            when floor(minute_of_day / 60) between 6 and 22 then true
            else false
        end as is_business_hours,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from time_spine
)

select * from time_attributes
    );
  
  