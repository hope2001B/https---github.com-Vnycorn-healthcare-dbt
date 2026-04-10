-- kpi_appointment_completion_rate.sql
{{
    config(
        materialized='table',
        tags=['kpis', 'marts']
    )
}}

select
    date_trunc('month', appointment_at) as month,
    count(*) as total_appointments,
    sum(case when appointment_status = 'completed' then 1 else 0 end) as completed,
    sum(case when no_show_flag = true then 1 else 0 end) as no_shows,
    round(100.0 * sum(case when appointment_status = 'completed' then 1 else 0 end) / count(*), 1) as completion_rate,
    round(100.0 * sum(case when no_show_flag = true then 1 else 0 end) / count(*), 1) as no_show_rate
from {{ ref('stg_appointments__appointments') }}
group by 1
order by 1

