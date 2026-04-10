
  
    
    

    create  table
      "food_delivery"."dev_marts"."kpi_grievance_resolution_time__dbt_tmp"
  
    as (
      -- kpi_grievance_resolution_time.sql


select
    date_trunc('month', submitted_at) as month,
    count(*) as total_grievances,
    sum(case when severity = 'critical' then 1 else 0 end) as critical_grievances,
    sum(case when status in ('resolved', 'closed') then 1 else 0 end) as resolved_grievances,
    round(avg(days_to_resolution), 1) as avg_resolution_days,
    round(100.0 * sum(case when status in ('resolved', 'closed') then 1 else 0 end) / count(*), 1) as resolution_rate
from "food_delivery"."dev_staging"."stg_grievances__grievances"
group by 1
order by 1
    );
  
  