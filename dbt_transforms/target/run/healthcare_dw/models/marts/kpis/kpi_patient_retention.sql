
  
    
    

    create  table
      "food_delivery"."dev_marts"."kpi_patient_retention__dbt_tmp"
  
    as (
      -- kpi_patient_retention.sql


select
    date_trunc('month', appointment_at) as month,
    count(distinct customer_id) as total_patients,
    count(distinct case when appointment_status = 'completed' then customer_id end) as active_patients,
    round(100.0 * count(distinct case when appointment_status = 'completed' then customer_id end) / count(distinct customer_id), 1) as patient_retention_rate
from "food_delivery"."dev_staging"."stg_appointments__appointments"
group by 1
order by 1
    );
  
  