
  
  create view "food_delivery"."dev_intermediate"."int_hospitals__bed_capacity_patterns__dbt_tmp" as (
    

/*
    facility Capacity and Timing Patterns

    Analyzes encounter volume by hour and day of week, identifies peak periods,
    and evaluates facility capacity utilization. Helps with demand forecasting
    and operational capacity planning.

    Grain: One row per facility
*/

with facilities as (
    select
        restaurant_id,
        estimated_intake_time
    from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

hours as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospital_hours"
),

-- Hourly encounter distribution per facility
hourly_encounters as (
    select
        restaurant_id,
        extract(hour from created_at) as encounter_hour,
        count(*) as encounters_in_hour
    from encounters
    where claim_status = 'approved'
    group by restaurant_id, extract(hour from created_at)
),

-- Peak hour per facility
peak_hour as (
    select
        restaurant_id,
        encounter_hour as peak_encounter_hour,
        encounters_in_hour as peak_hour_encounters
    from hourly_encounters
    qualify row_number() over (partition by restaurant_id order by encounters_in_hour desc) = 1
),

-- Day of week distribution
dow_encounters as (
    select
        restaurant_id,
        dayofweek(created_at) as encounter_dow,
        count(*) as encounters_on_dow
    from encounters
    where claim_status = 'approved'
    group by restaurant_id, dayofweek(created_at)
),

-- Peak day per facility
peak_day as (
    select
        restaurant_id,
        encounter_dow as peak_encounter_day,
        encounters_on_dow as peak_day_encounters
    from dow_encounters
    qualify row_number() over (partition by restaurant_id order by encounters_on_dow desc) = 1
),

-- Peak period analysis (lunch vs dinner)
peak_period_analysis as (
    select
        restaurant_id,
        count(case when extract(hour from created_at) between
            8 and 17
            then 1 end) as lunch_peak_encounters,
        count(case when extract(hour from created_at) between
             and 
            then 1 end) as dinner_peak_encounters,
        count(case when extract(hour from created_at) not between
            8 and 17
            and extract(hour from created_at) not between
             and 
            then 1 end) as off_peak_encounters,
        count(*) as total_encounters_for_peak
    from encounters
    where claim_status = 'approved'
    group by restaurant_id
),

-- Weekend vs weekday volume
weekend_weekday as (
    select
        restaurant_id,
        count(case when dayofweek(created_at) in (0, 6) then 1 end) as weekend_encounters,
        count(case when dayofweek(created_at) not in (0, 6) then 1 end) as weekday_encounters,
        count(*) as total_encounters_for_wknd
    from encounters
    where claim_status = 'approved'
    group by restaurant_id
),

-- Daily encounter volume stats (for capacity estimation)
daily_volume as (
    select
        restaurant_id,
        date(created_at) as encounter_date,
        count(*) as daily_encounters
    from encounters
    where claim_status = 'approved'
    group by restaurant_id, date(created_at)
),

daily_volume_stats as (
    select
        restaurant_id,
        avg(daily_encounters) as avg_daily_encounters,
        min(daily_encounters) as min_daily_encounters,
        max(daily_encounters) as max_daily_encounters,
        median(daily_encounters) as median_daily_encounters,
        stddev(daily_encounters) as stddev_daily_encounters,
        count(*) as days_with_encounters
    from daily_volume
    group by restaurant_id
),

-- Operating hours summary
operating_hours as (
    select
        restaurant_id,
        count(case when is_closed = false then 1 end) as open_days_per_week,
        count(case when is_24_hours = true then 1 end) as twenty_four_hour_days,
        avg(
            case when is_closed = false and is_24_hours = false
                and close_time is not null and open_time is not null
                then datediff('minute', open_time::TIMESTAMP, close_time::TIMESTAMP) / 60.0
                else null
            end
        ) as avg_open_hours_per_day,
        avg(
            case when encounter_close_time is not null and open_time is not null
                then datediff('minute', open_time::TIMESTAMP, encounter_close_time::TIMESTAMP) / 60.0
                else null
            end
        ) as avg_encounter_hours_per_day
    from hours
    group by restaurant_id
),

-- Recent 30-day capacity
recent_capacity as (
    select
        restaurant_id,
        count(*) as recent_total_encounters,
        count(distinct date(created_at)) as recent_active_days,
        avg(1.0) as placeholder -- to aggregate
    from encounters
    where claim_status = 'approved'
      and created_at >= current_date - interval '30' day
    group by restaurant_id
),

recent_daily_avg as (
    select
        restaurant_id,
        


    CASE
        WHEN recent_active_days IS NULL OR recent_active_days = 0
        THEN 0
        ELSE CAST(recent_total_encounters AS DOUBLE) / CAST(recent_active_days AS DOUBLE)
    END

 as recent_avg_daily_encounters
    from recent_capacity
),

final as (
    select
        r.restaurant_id,
        


    MD5(
        COALESCE(CAST(r.restaurant_id AS VARCHAR), '_NULL_')
    )

 as facility_key,
        r.estimated_intake_time,

        -- Peak hour
        ph.peak_encounter_hour,
        coalesce(ph.peak_hour_encounters, 0) as peak_hour_encounters,

        -- Peak day
        pd.peak_encounter_day,
        coalesce(pd.peak_day_encounters, 0) as peak_day_encounters,

        -- Peak period breakdown
        coalesce(ppa.lunch_peak_encounters, 0) as lunch_peak_encounters,
        coalesce(ppa.dinner_peak_encounters, 0) as dinner_peak_encounters,
        coalesce(ppa.off_peak_encounters, 0) as off_peak_encounters,
        


    CASE
        WHEN ppa.total_encounters_for_peak IS NULL OR ppa.total_encounters_for_peak = 0
        THEN 0
        ELSE CAST(ppa.lunch_peak_encounters AS DOUBLE) / CAST(ppa.total_encounters_for_peak AS DOUBLE)
    END

 as lunch_peak_pct,
        


    CASE
        WHEN ppa.total_encounters_for_peak IS NULL OR ppa.total_encounters_for_peak = 0
        THEN 0
        ELSE CAST(ppa.dinner_peak_encounters AS DOUBLE) / CAST(ppa.total_encounters_for_peak AS DOUBLE)
    END

 as dinner_peak_pct,
        


    CASE
        WHEN ppa.total_encounters_for_peak IS NULL OR ppa.total_encounters_for_peak = 0
        THEN 0
        ELSE CAST(ppa.off_peak_encounters AS DOUBLE) / CAST(ppa.total_encounters_for_peak AS DOUBLE)
    END

 as off_peak_pct,

        -- Dominant peak
        case
            when coalesce(ppa.lunch_peak_encounters, 0) > coalesce(ppa.dinner_peak_encounters, 0) then 'lunch'
            when coalesce(ppa.dinner_peak_encounters, 0) > coalesce(ppa.lunch_peak_encounters, 0) then 'dinner'
            else 'balanced'
        end as dominant_peak_period,

        -- Weekend vs weekday
        coalesce(ww.weekend_encounters, 0) as weekend_encounters,
        coalesce(ww.weekday_encounters, 0) as weekday_encounters,
        


    CASE
        WHEN ww.total_encounters_for_wknd IS NULL OR ww.total_encounters_for_wknd = 0
        THEN 0
        ELSE CAST(ww.weekend_encounters AS DOUBLE) / CAST(ww.total_encounters_for_wknd AS DOUBLE)
    END

 as weekend_encounter_pct,
        case
            when 


    CASE
        WHEN ww.total_encounters_for_wknd IS NULL OR ww.total_encounters_for_wknd = 0
        THEN 0
        ELSE CAST(ww.weekend_encounters AS DOUBLE) / CAST(ww.total_encounters_for_wknd AS DOUBLE)
    END

 >= 0.4 then 'weekend_heavy'
            when 


    CASE
        WHEN ww.total_encounters_for_wknd IS NULL OR ww.total_encounters_for_wknd = 0
        THEN 0
        ELSE CAST(ww.weekend_encounters AS DOUBLE) / CAST(ww.total_encounters_for_wknd AS DOUBLE)
    END

 <= 0.2 then 'weekday_heavy'
            else 'balanced'
        end as weekly_pattern_type,

        -- Daily volume stats
        round(dvs.avg_daily_encounters, 1) as avg_daily_encounters,
        dvs.min_daily_encounters,
        dvs.max_daily_encounters,
        round(dvs.median_daily_encounters, 1) as median_daily_encounters,
        round(dvs.stddev_daily_encounters, 2) as stddev_daily_encounters,
        coalesce(dvs.days_with_encounters, 0) as days_with_encounters,

        -- encounter volume variability (coefficient of variation)
        round(


    CASE
        WHEN dvs.avg_daily_encounters IS NULL OR dvs.avg_daily_encounters = 0
        THEN 0
        ELSE CAST(dvs.stddev_daily_encounters AS DOUBLE) / CAST(dvs.avg_daily_encounters AS DOUBLE)
    END

, 3) as encounter_volume_cv,
        case
            when 


    CASE
        WHEN dvs.avg_daily_encounters IS NULL OR dvs.avg_daily_encounters = 0
        THEN 0
        ELSE CAST(dvs.stddev_daily_encounters AS DOUBLE) / CAST(dvs.avg_daily_encounters AS DOUBLE)
    END

 < 0.3 then 'consistent'
            when 


    CASE
        WHEN dvs.avg_daily_encounters IS NULL OR dvs.avg_daily_encounters = 0
        THEN 0
        ELSE CAST(dvs.stddev_daily_encounters AS DOUBLE) / CAST(dvs.avg_daily_encounters AS DOUBLE)
    END

 < 0.6 then 'moderate'
            else 'volatile'
        end as volume_consistency,

        -- Operating hours
        coalesce(oh.open_days_per_week, 0) as open_days_per_week,
        coalesce(oh.twenty_four_hour_days, 0) as twenty_four_hour_days,
        round(oh.avg_open_hours_per_day, 1) as avg_open_hours_per_day,
        round(oh.avg_encounter_hours_per_day, 1) as avg_encounter_hours_per_day,

        -- encounters per open hour (capacity utilization proxy)
        round(


    CASE
        WHEN oh.avg_open_hours_per_day IS NULL OR oh.avg_open_hours_per_day = 0
        THEN 0
        ELSE CAST(dvs.avg_daily_encounters AS DOUBLE) / CAST(oh.avg_open_hours_per_day AS DOUBLE)
    END

, 2)
            as avg_encounters_per_open_hour,

        -- Recent 30-day capacity
        coalesce(rc.recent_total_encounters, 0) as recent_total_encounters,
        coalesce(rc.recent_active_days, 0) as recent_active_days,
        round(rda.recent_avg_daily_encounters, 1) as recent_avg_daily_encounters,

        -- Capacity trend
        case
            when rda.recent_avg_daily_encounters > dvs.avg_daily_encounters * 1.15 then 'growing'
            when rda.recent_avg_daily_encounters < dvs.avg_daily_encounters * 0.85 then 'declining'
            else 'stable'
        end as capacity_trend

    from facilities r
    left join peak_hour ph on r.restaurant_id = ph.restaurant_id
    left join peak_day pd on r.restaurant_id = pd.restaurant_id
    left join peak_period_analysis ppa on r.restaurant_id = ppa.restaurant_id
    left join weekend_weekday ww on r.restaurant_id = ww.restaurant_id
    left join daily_volume_stats dvs on r.restaurant_id = dvs.restaurant_id
    left join operating_hours oh on r.restaurant_id = oh.restaurant_id
    left join recent_capacity rc on r.restaurant_id = rc.restaurant_id
    left join recent_daily_avg rda on r.restaurant_id = rda.restaurant_id
)

select * from final
  );
