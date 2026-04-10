
  
  create view "food_delivery"."dev_intermediate"."int_grievances__ticket_volume_trends__dbt_tmp" as (
    

/*
    Ticket Volume Trends

    Computes ticket volume trends with rolling averages and period-over-period
    comparisons. Used for capacity planning, staffing forecasting, and
    identifying seasonal or event-driven volume spikes.

    Grain: One row per day
    Primary key: ticket_date
*/

with tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_categories"
),

daily_volume as (
    select
        date(t.created_at) as ticket_date,
        count(*) as total_tickets,
        count(distinct t.customer_id) as unique_patients,
        count(distinct t.order_id) as unique_encounters,

        -- Channel breakdown
        count(case when t.channel = 'chat' then 1 end) as chat_tickets,
        count(case when t.channel = 'email' then 1 end) as email_tickets,
        count(case when t.channel = 'phone' then 1 end) as phone_tickets,
        count(case when t.channel = 'in_app' then 1 end) as in_app_tickets,

        -- Hourly distribution metrics
        count(case when extract(hour from t.created_at) between 6 and 11 then 1 end) as morning_tickets,
        count(case when extract(hour from t.created_at) between 12 and 17 then 1 end) as afternoon_tickets,
        count(case when extract(hour from t.created_at) between 18 and 23 then 1 end) as evening_tickets,
        count(case when extract(hour from t.created_at) between 0 and 5 then 1 end) as overnight_tickets

    from tickets t
    group by date(t.created_at)
),

with_trends as (
    select
        ticket_date,
        total_tickets,
        unique_patients,
        unique_encounters,

        -- Channel breakdown
        chat_tickets,
        email_tickets,
        phone_tickets,
        in_app_tickets,

        -- Time-of-day breakdown
        morning_tickets,
        afternoon_tickets,
        evening_tickets,
        overnight_tickets,

        -- Rolling averages
        avg(total_tickets) over (
            order by ticket_date
            rows between 6 preceding and current row
        ) as rolling_7d_avg_tickets,

        avg(total_tickets) over (
            order by ticket_date
            rows between 29 preceding and current row
        ) as rolling_30d_avg_tickets,

        -- Previous period comparisons
        lag(total_tickets, 1) over (order by ticket_date) as prev_day_tickets,
        lag(total_tickets, 7) over (order by ticket_date) as same_day_last_week_tickets,

        -- Cumulative volume
        sum(total_tickets) over (
            order by ticket_date
            rows between unbounded preceding and current row
        ) as cumulative_tickets

    from daily_volume
),

final as (
    select
        


    MD5(
        COALESCE(CAST(ticket_date AS VARCHAR), '_NULL_')
    )

 as trend_key,
        ticket_date,
        extract(year from ticket_date) as year,
        extract(month from ticket_date) as month,
        extract(week from ticket_date) as week_number,
        dayname(ticket_date) as day_name,
        dayofweek(ticket_date) as day_of_week,

        -- Volume
        total_tickets,
        unique_patients,
        unique_encounters,

        -- Channel breakdown
        chat_tickets,
        email_tickets,
        phone_tickets,
        in_app_tickets,

        -- Time-of-day breakdown
        morning_tickets,
        afternoon_tickets,
        evening_tickets,
        overnight_tickets,

        -- Rolling averages
        round(rolling_7d_avg_tickets, 2) as rolling_7d_avg_tickets,
        round(rolling_30d_avg_tickets, 2) as rolling_30d_avg_tickets,

        -- Day-over-day change
        total_tickets - coalesce(prev_day_tickets, 0) as dod_change,
        


    ROUND(
        CASE
            WHEN prev_day_tickets IS NULL OR prev_day_tickets = 0
            THEN 0
            ELSE (CAST(total_tickets - prev_day_tickets AS DOUBLE) / CAST(prev_day_tickets AS DOUBLE)) * 100
        END,
        2
    )

 as dod_change_pct,

        -- Week-over-week change
        total_tickets - coalesce(same_day_last_week_tickets, 0) as wow_change,
        


    ROUND(
        CASE
            WHEN same_day_last_week_tickets IS NULL OR same_day_last_week_tickets = 0
            THEN 0
            ELSE (CAST(total_tickets - same_day_last_week_tickets AS DOUBLE) / CAST(same_day_last_week_tickets AS DOUBLE)) * 100
        END,
        2
    )

 as wow_change_pct,

        -- Volume vs rolling average (spike detection)
        case
            when rolling_7d_avg_tickets > 0
                 and total_tickets > rolling_7d_avg_tickets * 1.5
            then 'spike'
            when rolling_7d_avg_tickets > 0
                 and total_tickets < rolling_7d_avg_tickets * 0.5
            then 'dip'
            else 'normal'
        end as volume_anomaly,

        cumulative_tickets

    from with_trends
)

select * from final
  );
