
    
    

select
    month as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."kpi_appointment_completion_rate"
where month is not null
group by month
having count(*) > 1


