
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_date__dbt_tmp"
  
    as (
      

/*
    Date Dimension

    Comprehensive date dimension with fiscal periods, 
    holiday flags, and food encounter specific attributes.

    Grain: One row per date
*/

with date_spine as (
    
    
with base_dates as (
    
    with date_spine as
(

    





with rawdata as (

    

    

    with p as (
        select 0 as generated_number union all select 1
    ), unioned as (

    select

    
    p0.generated_number * power(2, 0)
     + 
    
    p1.generated_number * power(2, 1)
     + 
    
    p2.generated_number * power(2, 2)
     + 
    
    p3.generated_number * power(2, 3)
     + 
    
    p4.generated_number * power(2, 4)
     + 
    
    p5.generated_number * power(2, 5)
     + 
    
    p6.generated_number * power(2, 6)
     + 
    
    p7.generated_number * power(2, 7)
     + 
    
    p8.generated_number * power(2, 8)
     + 
    
    p9.generated_number * power(2, 9)
     + 
    
    p10.generated_number * power(2, 10)
     + 
    
    p11.generated_number * power(2, 11)
    
    
    + 1
    as generated_number

    from

    
    p as p0
     cross join 
    
    p as p1
     cross join 
    
    p as p2
     cross join 
    
    p as p3
     cross join 
    
    p as p4
     cross join 
    
    p as p5
     cross join 
    
    p as p6
     cross join 
    
    p as p7
     cross join 
    
    p as p8
     cross join 
    
    p as p9
     cross join 
    
    p as p10
     cross join 
    
    p as p11
    
    

    )

    select *
    from unioned
    where generated_number <= 4017
    order by generated_number



),

all_periods as (

    select (
        

    (cast('2020-01-01' as timestamp) + cast((row_number() over (order by 1) - 1) as bigint) * interval 1 day)
    ) as date_day
    from rawdata

),

filtered as (

    select *
    from all_periods
    where date_day <= cast('2030-12-31' as timestamp)

)

select * from filtered



)
select
    cast(d.date_day as timestamp) as date_day
from
    date_spine d


),
dates_with_prior_year_dates as (

    select
        cast(d.date_day as date) as date_day,
        cast(

    (d.date_day + cast(-1 as bigint) * interval 1 year) as date) as prior_year_date_day,
        cast(

    (d.date_day + cast(-364 as bigint) * interval 1 day) as date) as prior_year_over_year_date_day
    from
    	base_dates d

)
select
    d.date_day,
    cast(

    (d.date_day + cast(-1 as bigint) * interval 1 day) as date) as prior_date_day,
    cast(

    (d.date_day + cast(1 as bigint) * interval 1 day) as date) as next_date_day,
    d.prior_year_date_day as prior_year_date_day,
    d.prior_year_over_year_date_day,
    -- Sunday(1) to Saturday (7)
        cast(date_part('dow', d.date_day) + 1 as integer) as day_of_week,
    -- Monday(1) to Sunday (7)
        cast(date_part('isodow', d.date_day) as integer) as day_of_week_iso,
    dayname(d.date_day) as day_of_week_name,
    substr(dayname(d.date_day), 1, 3) as day_of_week_name_short,
    date_part('day', d.date_day) as day_of_month,
    date_part('dayofyear', d.date_day) as day_of_year,

    -- Sunday as week start date
cast(

    (date_trunc('week', 

    (d.date_day + cast(1 as bigint) * interval 1 day)) + cast(-1 as bigint) * interval 1 day) as date) as week_start_date,
    cast(

    (-- Sunday as week start date
cast(

    (date_trunc('week', 

    (d.date_day + cast(1 as bigint) * interval 1 day)) + cast(-1 as bigint) * interval 1 day) as date) + cast(6 as bigint) * interval 1 day) as date) as week_end_date,
    -- Sunday as week start date
cast(

    (date_trunc('week', 

    (d.prior_year_over_year_date_day + cast(1 as bigint) * interval 1 day)) + cast(-1 as bigint) * interval 1 day) as date) as prior_year_week_start_date,
    cast(

    (-- Sunday as week start date
cast(

    (date_trunc('week', 

    (d.prior_year_over_year_date_day + cast(1 as bigint) * interval 1 day)) + cast(-1 as bigint) * interval 1 day) as date) + cast(6 as bigint) * interval 1 day) as date) as prior_year_week_end_date,
    cast(ceil(dayofyear(d.date_day) / 7) as int) as week_of_year,

    cast(date_trunc('week', d.date_day) as date) as iso_week_start_date,
    cast(

    (cast(date_trunc('week', d.date_day) as date) + cast(6 as bigint) * interval 1 day) as date) as iso_week_end_date,
    cast(date_trunc('week', d.prior_year_over_year_date_day) as date) as prior_year_iso_week_start_date,
    cast(

    (cast(date_trunc('week', d.prior_year_over_year_date_day) as date) + cast(6 as bigint) * interval 1 day) as date) as prior_year_iso_week_end_date,
    -- postgresql week is isoweek, the first week of a year containing January 4 of that year.
cast(date_part('week', d.date_day) as integer) as iso_week_of_year,

    cast(ceil(dayofyear(d.prior_year_over_year_date_day) / 7) as int) as prior_year_week_of_year,
    -- postgresql week is isoweek, the first week of a year containing January 4 of that year.
cast(date_part('week', d.prior_year_over_year_date_day) as integer) as prior_year_iso_week_of_year,

    cast(date_part('month', d.date_day) as integer) as month_of_year,
    monthname(d.date_day)  as month_name,
    substr(monthname(d.date_day), 1, 3)  as month_name_short,

    cast(date_trunc('month', d.date_day) as date) as month_start_date,
    cast(cast(
        

    (

    (date_trunc('month', d.date_day) + cast(1 as bigint) * interval 1 month) + cast(-1 as bigint) * interval 1 day)
        as date) as date) as month_end_date,

    cast(date_trunc('month', d.prior_year_date_day) as date) as prior_year_month_start_date,
    cast(cast(
        

    (

    (date_trunc('month', d.prior_year_date_day) + cast(1 as bigint) * interval 1 month) + cast(-1 as bigint) * interval 1 day)
        as date) as date) as prior_year_month_end_date,

    cast(date_part('quarter', d.date_day) as integer) as quarter_of_year,
    cast(date_trunc('quarter', d.date_day) as date) as quarter_start_date,
    cast(-- duckdb dateadd does not support quarter interval.
    cast(
        

    (

    (date_trunc('quarter', d.date_day) + cast(3 as bigint) * interval 1 month) + cast(-1 as bigint) * interval 1 day)
        as date) as date) as quarter_end_date,

    cast(date_part('year', d.date_day) as integer) as year_number,
    cast(date_trunc('year', d.date_day) as date) as year_start_date,
    cast(cast(
        

    (

    (date_trunc('year', d.date_day) + cast(1 as bigint) * interval 1 year) + cast(-1 as bigint) * interval 1 day)
        as date) as date) as year_end_date
from
    dates_with_prior_year_dates d
order by 1

 
    -- end date needs to be updated periodically to maintain future dates in the dimension
),

enhanced_dates as (
    select
        -- Primary key
        md5(cast(coalesce(cast(date_day as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as date_sk,
        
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
    );
  
  