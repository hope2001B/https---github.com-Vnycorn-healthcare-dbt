{{
    config(
        materialized='table',
        unique_key='date_sk',
        tags=['marts', 'core', 'dimensions', 'date']
    )
}}

/*
    Date Dimension

    Comprehensive date dimension with fiscal periods, 
    holiday flags, and food encounter specific attributes.

    Grain: One row per date
*/

with date_spine as (
    {{ dbt_date.get_date_dimension("2020-01-01", "2030-12-31") }} 
    -- end date needs to be updated periodically to maintain future dates in the dimension
),

enhanced_dates as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['date_day']) }} as date_sk,
        
        -- Standard date attributes
        date_day,
        prior_date_day,
        next_date_day,
        
        -- Year attributes
        year_number,
        year_start_date,
        year_end_date,
        
        -- Quarter attributes
        quarter_of_year,
        quarter_start_date,
        quarter_end_date,
        
        -- Month attributes
        month_of_year,
        month_name,
        month_start_date,
        month_end_date,
        
        -- Week attributes  
        week_of_year,
        week_start_date,
        week_end_date,
        
        -- Day attributes
        day_of_week,
        day_of_week_iso,
        day_of_week_name,
        day_of_month,
        day_of_year,
        
        -- Fiscal periods (assume fiscal year starts in February)
        case 
            when month_of_year >= 2 then year_number
            else year_number - 1
        end as fiscal_year,
        
        case 
            when month_of_year >= 2 then month_of_year - 1
            else month_of_year + 11
        end as fiscal_month,
        
        case
            when month_of_year between 2 and 4 then 1
            when month_of_year between 5 and 7 then 2
            when month_of_year between 8 and 10 then 3
            else 4
        end as fiscal_quarter,
        
        -- Holiday flags (basic US holidays - customize as needed)
        case 
            when month_of_year = 1 and day_of_month = 1 then true
            when month_of_year = 7 and day_of_month = 4 then true
            when month_of_year = 12 and day_of_month = 25 then true
            when month_of_year = 11 and day_of_week = 5 and day_of_month between 22 and 28 then true -- Thanksgiving
            else false
        end as is_holiday,
        
        -- Weekend flag
        case when day_of_week in (1, 7) then true else false end as is_weekend,
        
        -- Peak encounter days (Friday, Saturday)
        case when day_of_week in (6, 7) then true else false end as is_peak_encounter_day,
        
        -- Day type
        case
            when day_of_week in (1, 7) then 'Weekend'
            when month_of_year = 1 and day_of_month = 1 then 'Holiday'
            when month_of_year = 7 and day_of_month = 4 then 'Holiday'
            when month_of_year = 12 and day_of_month = 25 then 'Holiday'
            when month_of_year = 11 and day_of_week = 5 and day_of_month between 22 and 28 then 'Holiday'
            else 'Weekday'
        end as day_type,
        
        -- Same day last year
        date_day - INTERVAL '1 year' as same_day_last_year,
        
        -- Same day last month  
        date_day - INTERVAL '1 month' as same_day_last_month,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from date_spine
)

select * from enhanced_dates

