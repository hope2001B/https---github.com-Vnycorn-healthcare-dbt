
    
    

select
    month as unique_field,
    count(*) as n_records

from "healthcare"."dev_marts"."kpi_grievance_resolution_time"
where month is not null
group by month
having count(*) > 1


