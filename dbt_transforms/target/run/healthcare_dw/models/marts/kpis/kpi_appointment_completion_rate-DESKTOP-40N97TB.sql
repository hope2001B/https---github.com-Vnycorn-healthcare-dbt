
  
    
    

    create  table
      "food_delivery"."dev_marts"."kpi_appointment_completion_rate__dbt_tmp"
  
    as (
      -- kpi_appointment_completion_rate.sql


select
    date_trunc('month', appointment_date) as month,
    count(*) as total_appointments,
    sum(case when appointment_status = 'completed' then 1 else 0 end) as completed,
    sum(case when null::boolean = true then 1 else 0 end) as no_shows,
    round(100.0 * sum(case when appointment_status = 'completed' then 1 else 0 end) / count(*), 1) as completion_rate,
    round(100.0 * sum(case when null::boolean = true then 1 else 0 end) / count(*), 1) as no_show_rate
from "food_delivery"."dev_staging"."stg_appointments__appointments"
group by 1
order by 1
    );
  
  